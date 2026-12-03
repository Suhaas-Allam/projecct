-----BrainStorm-----

BrainStorm is a task-management website designed to help students and other users organize their responsibilities and manage their time. Users can create tasks, set priority levels, enter due dates, and estimate completion times. The application organizes tasks to help users determine what needs their attention first.

-----Features-----

Task Management: Add, edit, delete, and complete tasks.

Automatic Organization: Organizes tasks based on priority and deadlines.

Eisenhower Matrix: Sorts tasks based on importance and urgency.

User Accounts: Create an account and log in to manage personal tasks.

Dark and Light Mode: Switch between two appearance options.

Task Tracking: Keep track of upcoming, overdue, and completed tasks.


-----Getting Started-----

BrainStorm currently runs locally and requires Python and a code editor that supports Flask, such as IntelliJ IDEA.

-----Requirements-----

Python 3.12 or later
IntelliJ IDEA or another Python-compatible editor
Flask

-----Installation-----

Download or clone the BrainStorm project files.
Open IntelliJ IDEA.
Select File → Open and choose the BrainStorm project folder.
Make sure Python is installed and configured as the project's interpreter.
Open the terminal inside IntelliJ.
Install Flask by running the following line of code in the terminal:

pip install flask

Run app.py to start the application.
Open the local address displayed in the terminal, usually http://127.0.0.1:5000, in your web browser.

-----Project Structure-----

BrainStorm/

│

├── static/

│   └── style.css

│

├── templates/

│   ├── auth.html

│   └── index.html

│

├── app.py

├── project.py

├── tasks.db

├── tasks.json

└── img.png

app.py: Main Flask application that handles the website's functionality.
project.py: Additional Python project file.
templates/: Contains the HTML pages.
static/style.css: Controls the website's design.
tasks.db: Database file.
tasks.json: Stores task data.
img.png: Image asset used by the project.

-----Languages Used-----

Python
Flask
HTML
CSS
SQLite

-----Project Purpose-----

BrainStorm was created to make managing multiple responsibilities easier. Its goal is to help users stay organized, understand their priorities, and spend less time planning and more time completing their work.

BrainStorm: Organize your tasks. Manage your time. Stay productive.
