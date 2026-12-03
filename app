from flask import Flask, render_template, request, redirect, url_for, flash, session
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps
import datetime
import sqlite3
import os
import uuid

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY", "dev-only-secret-key")

DATABASE = os.path.join(app.root_path, "tasks.db")

priority_order = {
    "HIGH": 1,
    "MEDIUM": 2,
    "LOW": 3
}

MAX_NAME_LENGTH = 100
SOON_DAYS = 3


def get_db():
    connection = sqlite3.connect(DATABASE)
    connection.row_factory = sqlite3.Row
    return connection


def init_db():
    connection = get_db()

    connection.execute("""CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE NOT NULL,password TEXT NOT NULL)""")

    connection.execute("""
        CREATE TABLE IF NOT EXISTS tasks (id TEXT PRIMARY KEY, user_id INTEGER NOT NULL,
            name TEXT NOT NULL, priority TEXT NOT NULL, important INTEGER NOT NULL DEFAULT 1,
            due_date TEXT NOT NULL, completion_time REAL NOT NULL,
            completed INTEGER NOT NULL DEFAULT 0, FOREIGN KEY (user_id) REFERENCES users(id))""")

    connection.commit()
    connection.close()


def login_required(function):
    @wraps(function)
    def decorated_function(*args, **kwargs):
        if "user_id" not in session:
            flash("Please log in to access your tasks.", "error")
            return redirect(url_for("login"))

        return function(*args, **kwargs)

    return decorated_function


def find_task(task_id):
    connection = get_db()

    task = connection.execute("""SELECT * FROM tasks WHERE id = ? AND user_id = ?""",
                              (task_id, session["user_id"])).fetchone()

    connection.close()
    return task


def get_user_tasks():
    connection = get_db()

    rows = connection.execute(""" SELECT * FROM tasks WHERE user_id = ?""",
                              (session["user_id"],)).fetchall()

    connection.close()

    tasks = []

    for row in rows:
        task = dict(row)
        task["due_date"] = datetime.datetime.fromisoformat(task["due_date"])
        task["important"] = bool(task["important"])
        task["completed"] = bool(task["completed"])
        tasks.append(task)

    return tasks


def save_task(task):
    connection = get_db()

    connection.execute("""
        INSERT INTO tasks
        (id, user_id, name, priority, important, due_date, completion_time, completed) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)""",
        (
        task["id"], session["user_id"], task["name"], task["priority"], int(task["important"]),
        task["due_date"].isoformat(), task["completion_time"], int(task["completed"])))

    connection.commit()
    connection.close()


def update_task(task_id, data):
    connection = get_db()

    connection.execute("""UPDATE tasks SET name = ?, priority = ?, important = ?, due_date = ?, completion_time = ? WHERE id = ? AND user_id = ?""",
        (
        data["name"], data["priority"], int(data["important"]), data["due_date"].isoformat(),
        data["completion_time"], task_id, session["user_id"]))

    connection.commit()
    connection.close()


def days_until(task):
    return (task["due_date"].date() - datetime.date.today()).days


def is_urgent(task):
    return days_until(task) <= SOON_DAYS


def is_overdue(task):
    return not task["completed"] and days_until(task) < 0


def get_quadrant(task):
    if task["important"] and is_urgent(task):
        return "do"

    if task["important"] and not is_urgent(task):
        return "schedule"

    if not task["important"] and is_urgent(task):
        return "delegate"

    return "eliminate"



def due_info(task):
    days = days_until(task)

    if task["completed"]:
        return "Completed", "done"

    if days < 0:
        count = abs(days)
        return f"{count} day{'s' if count != 1 else ''} overdue", "overdue"

    if days == 0:
        return "Due today", "today"

    if days == 1:
        return "Due tomorrow", "soon"

    if days <= SOON_DAYS:
        return f"Due in {days} days", "later"

    return f"Due in {days} days", "later"



def parse_task_form(form):
    name = form.get("name", "").strip()
    priority = form.get("priority", "").upper()
    important = form.get("important", "")

    due_text = form.get("due_date", "")
    time_text = form.get("completion_time", "")

    if not name:
        return None, "Please enter a task name."

    if len(name) > MAX_NAME_LENGTH:
        return None, f"Task names must be {MAX_NAME_LENGTH} characters or fewer."

    if priority not in priority_order:
        return None, "Please select a valid priority."

    if important not in ("yes", "no"):
        return None, "Please select the task's importance."

    try:
        due_date = datetime.datetime.strptime(due_text, "%Y-%m-%d")
    except ValueError:
        return None, "Please enter a valid due date."

    try:
        completion_time = float(time_text)
    except ValueError:
        return None, "Please enter a valid estimated time."

    if not 0 < completion_time <= 1000:
        return None, "Estimated time must be greater than 0 and at most 1000 hours."

    return {
        "name": name,
        "priority": priority,
        "important": important == "yes",
        "due_date": due_date,
        "completion_time": completion_time
    }, None


@app.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        if len(username) < 3:
            flash("Username must be at least 3 characters.", "error")
            return redirect(url_for("register"))

        if len(password) < 8:
            flash("Password must be at least 8 characters.", "error")
            return redirect(url_for("register"))

        hashed_password = generate_password_hash(password)

        connection = get_db()

        try:
            connection.execute("""INSERT INTO users (username, password) VALUES (?, ?)""", (username, hashed_password))

            connection.commit()

            user = connection.execute("""SELECT id FROM users WHERE username = ?""", (username,)).fetchone()

            session.clear()
            session["user_id"] = user["id"]
            session["username"] = username

            flash("Your account was created successfully!", "success")
            return redirect(url_for("home"))

        except sqlite3.IntegrityError:
            flash("That username is already taken.", "error")

        finally:
            connection.close()

    return render_template("auth.html", mode="register")


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        connection = get_db()

        user = connection.execute("""SELECT * FROM users WHERE username = ?""", (username,)).fetchone()

        connection.close()

        if user and check_password_hash(user["password"], password):
            session.clear()
            session["user_id"] = user["id"]
            session["username"] = user["username"]

            flash("Welcome back!", "success")
            return redirect(url_for("home"))

        flash("Incorrect username or password.", "error")

    return render_template("auth.html", mode="login")


@app.route("/logout", methods=["POST"])
@login_required
def logout():
    session.clear()
    flash("You have been logged out.", "success")
    return redirect(url_for("login"))


@app.route("/")
@login_required
def home():
    search = request.args.get("q", "").strip()
    priority_filter = request.args.get("priority", "").upper()
    sort_by = request.args.get("sort", "due")

    if sort_by not in ("due", "time", "priority"):
        sort_by = "due"

    task_list = get_user_tasks()

    visible = sorted(task_list, key=lambda task: (
        not task["important"],
        not is_urgent(task),
        task["due_date"]
    ))

    if sort_by == "time":
        visible.sort(key=lambda task: task["completion_time"])

    elif sort_by == "priority":
        visible.sort(key=lambda task: (
            priority_order[task["priority"]],
            task["due_date"]
        ))

    if search:
        visible = [
            task for task in visible
            if search.lower() in task["name"].lower()
        ]

    if priority_filter in priority_order:
        visible = [
            task for task in visible
            if task["priority"] == priority_filter
        ]

    quadrants = {
        "do": [],
        "schedule": [],
        "delegate": [],
        "eliminate": []
    }

    completed_tasks = []

    for task in visible:
        displayed = dict(task)
        displayed["due_label"], displayed["due_class"] = due_info(task)

        if task["completed"]:
            completed_tasks.append(displayed)
        else:
            quadrants[get_quadrant(task)].append(displayed)

    overdue_count = sum(1 for task in task_list if is_overdue(task))
    completed_count = sum(1 for task in task_list if task["completed"])

    remaining = [
        task for task in task_list if not task["completed"]
    ]

    stats = {
        "total": len(task_list),
        "overdue": overdue_count,
        "completed": completed_count,
        "hours_left": sum(task["completion_time"] for task in remaining)
    }

    return render_template(
        "index.html",
        quadrants=quadrants,
        completed_tasks=completed_tasks,
        stats=stats,
        today=datetime.date.today().isoformat(),
        search=search,
        priority_filter=priority_filter,
        sort_by=sort_by,
        filtering=bool(search or priority_filter in priority_order),
        max_name_length=MAX_NAME_LENGTH,
        username=session["username"]
    )


@app.route("/add", methods=["POST"])
@login_required
def add_task():
    data, error = parse_task_form(request.form)

    if error:
        flash(error, "error")
        return redirect(url_for("home"))

    data["id"] = uuid.uuid4().hex
    data["completed"] = False

    save_task(data)

    flash(f"Added '{data['name']}'.", "success")
    return redirect(url_for("home"))


@app.route("/complete/<task_id>", methods=["POST"])
@login_required
def complete_task(task_id):
    task = find_task(task_id)

    if task:
        connection = get_db()

        connection.execute("""UPDATE tasks SET completed = 1 WHERE id = ? AND user_id = ?""", (task_id, session["user_id"]))

        connection.commit()
        connection.close()

        flash(f"Completed '{task['name']}'. Nice work!", "success")

    return redirect(url_for("home"))


@app.route("/reopen/<task_id>", methods=["POST"])
@login_required
def reopen_task(task_id):
    task = find_task(task_id)

    if task:
        connection = get_db()

        connection.execute("""UPDATE tasks SET completed = 0 WHERE id = ? AND user_id = ? """, (task_id, session["user_id"]))

        connection.commit()
        connection.close()

        flash(f"Moved '{task['name']}' back to your to-do list.", "success")

    return redirect(url_for("home"))


@app.route("/delete/<task_id>", methods=["POST"])
@login_required
def delete_task(task_id):
    task = find_task(task_id)

    if task:
        connection = get_db()

        connection.execute("""DELETE FROM tasks WHERE id = ? AND user_id = ?""", (task_id, session["user_id"]))

        connection.commit()
        connection.close()

        flash(f"Deleted '{task['name']}'.", "success")

    return redirect(url_for("home"))


@app.route("/clear-completed", methods=["POST"])
@login_required
def clear_completed():
    connection = get_db()

    connection.execute("""DELETE FROM tasks WHERE user_id = ? AND completed = 1""", (session["user_id"],))

    connection.commit()
    connection.close()

    flash("Cleared completed tasks.", "success")
    return redirect(url_for("home"))


@app.route("/edit/<task_id>", methods=["POST"])
@login_required
def edit_task(task_id):
    task = find_task(task_id)

    if not task:
        return redirect(url_for("home"))

    data, error = parse_task_form(request.form)

    if error:
        flash(error, "error")
        return redirect(url_for("home"))

    update_task(task_id, data)

    flash(f"Saved changes to '{data['name']}'.", "success")
    return redirect(url_for("home"))


init_db()


if __name__ == "__main__":
    app.run(debug=True)
