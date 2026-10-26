from flask import Flask, render_template, request, redirect, url_for
import datetime
import json
import os

app = Flask(__name__)

priority_order = {
    "HIGH": 1,
    "MEDIUM": 2,
    "LOW": 3
}

task_list = []

def load_tasks():
    global task_list

    if os.path.exists("tasks.json"):
        try:
            with open("tasks.json", "r") as file:
                task_list = json.load(file)

            for task in task_list:
                task["due_date"] = datetime.datetime.strptime(
                    task["due_date"], "%Y-%m-%d %H:%M:%S"
                )

        except (ValueError, KeyError, TypeError, json.JSONDecodeError):
            task_list = []
    else:
        task_list = []


def save_tasks():
    with open("tasks.json", "w") as file:
        json.dump(task_list, file, default=str, indent=4)


def is_overdue(task):
    if task["completed"]:
        return False

    return task["due_date"].date() < datetime.date.today()


def sort_tasks():
    task_list.sort(
        key=lambda task: (
            task["completed"],
            0 if is_overdue(task) else 1,
            priority_order[task["priority"]],
            task["due_date"]
        )
    )


@app.route('/')
def home():
    sort_tasks()

    upcoming_tasks = []
    overdue_tasks = []
    completed_tasks = []

    for index, task in enumerate(task_list):
        displayed_task = task.copy()
        displayed_task["index"] = index

        if task["completed"]:
            completed_tasks.append(displayed_task)
        elif is_overdue(task):
            overdue_tasks.append(displayed_task)
        else:
            upcoming_tasks.append(displayed_task)

    return render_template(
        "index.html",
        upcoming_tasks=upcoming_tasks,
        overdue_tasks=overdue_tasks,
        completed_tasks=completed_tasks
    )

@app.route("/add", methods=["POST"])
def add_task():
    name = request.form.get("name", "").strip()
    priority = request.form.get("priority", "").upper()
    due_date = request.form.get("due_date", "")
    completion_time = request.form.get("completion_time", "")

    try:
        due_date = datetime.datetime.strptime(due_date, "%Y-%m-%d")
        completion_time = float(completion_time)

        if (
                not name
                or priority not in priority_order
                or completion_time <= 0
        ):
            return "Please enter valid task information.", 400

        task = {
            "name": name,
            "priority": priority,
            "due_date": due_date,
            "completion_time": completion_time,
            "completed": False
        }

        task_list.append(task)
        sort_tasks()
        save_tasks()

    except ValueError:
        return "Please enter a valid date and estimated time.", 400

    return redirect(url_for("home"))

@app.route("/complete/<int:task_index>", methods=["POST"])
def complete_task(task_index):
    if 0 <= task_index < len(task_list):
        task_list[task_index]["completed"] = True
        sort_tasks()
        save_tasks()

    return redirect(url_for("home"))

@app.route("/delete/<int:task_index>", methods=["POST"])
def delete_task(task_index):
    if 0 <= task_index < len(task_list):
        task_list.pop(task_index)
        save_tasks()

    return redirect(url_for("home"))
@app.route("/edit/<int:task_index>", methods=["POST"])
def edit_task(task_index):
    if not 0 <= task_index < len(task_list):
        return redirect(url_for("home"))

    task = task_list[task_index]

    name = request.form.get("name", "").strip()
    priority = request.form.get("priority", "").upper()
    due_date = request.form.get("due_date", "")
    completion_time = request.form.get("completion_time", "")

    if name:
        task["name"] = name

    if priority:
        if priority not in priority_order:
            return "Please select a valid priority.", 400
        task["priority"] = priority

    if due_date:
        try:
            task["due_date"] = datetime.datetime.strptime(
                due_date, "%Y-%m-%d"
            )
        except ValueError:
            return "Please enter a valid date.", 400

    if completion_time:
        try:
            new_time = float(completion_time)

            if new_time <= 0:
                return "Estimated time must be greater than zero.", 400

            task["completion_time"] = new_time

        except ValueError:
            return "Please enter a valid estimated time.", 400

    sort_tasks()
    save_tasks()

    return redirect(url_for("home"))


if __name__ == "__main__":
    load_tasks()
    app.run(host = '0.0.0.0', debug=True)
