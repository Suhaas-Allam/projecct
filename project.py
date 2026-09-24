import datetime
import json

priority_order = {
    "HIGH": 1,
    "MEDIUM": 2,
    "LOW": 3
}

def is_overdue(task):
    if task["completed"]:
        return False

    today = datetime.datetime.now()
    return task["due_date"] < today

def sort_tasks():
    task_list.sort(key=lambda task: (task["completed"],0 if is_overdue(task) else 1,priority_order[task["priority"]],task["due_date"]))

task_list = []
print("Enter your tasks (One at a time): ")
print("Type 'done' when you are finished.")
print()

while True:
    tasks = input("What task do you have to complete?: ")
    if tasks.lower() == 'done':
        print()
        break
    task = {
        "name": tasks.strip(),
        "priority": "",
        "due_date": None,
        "completion_time": 0,
        "completed": False
    }
    storage = json.dumps(task)
    task_list.append(task)
    print()
    print("Tasks:", [task["name"] for task in task_list])
    print()

    while True:
        priority = input("What is the priority of " + task["name"] + "? Enter High, Medium, or Low: ").lower()
        if priority == "high" or priority == "h":
            task["priority"] = "HIGH"
            break
        elif priority == "medium" or priority == "m":
            task["priority"] = "MEDIUM"
            break
        elif priority == "low" or priority == "l":
            task["priority"] = "LOW"
            break
        else:
            print("Please enter either 'High', 'Medium', or 'Low'.")
    print()

for task in task_list:
    while True:
        date_input = input("What is the due date for '" + task["name"] + "'? Use mm/dd/yyyy: ")
        try:
            task["due_date"] = datetime.datetime.strptime(date_input, "%m/%d/%Y")
            break
        except ValueError:
            print("Please enter the date in mm/dd/yyyy format.")

    while True:
        try:
            completion_time = float(input("How many hours do you estimate '" + task["name"] + "' will take? "))
            if completion_time > 0:
                task["completion_time"] = completion_time
                break
            else:
                print("Please enter a number greater than 0.")
        except ValueError:
            print("Please enter a number.")
    print()
sort_tasks()

print("----- YOUR TASKS -----")
for task in task_list:
    print()
    print("Task:", task["name"])
    print("Priority:", task["priority"])
    print("Due Date:", task["due_date"].strftime("%m/%d/%Y"))
    print("Estimated Time:", task["completion_time"], "hours")

    if is_overdue(task):
        print("Status: OVERDUE")
    elif task["completed"]:
        print("Status: COMPLETED")
    else:
        print("Status: NOT COMPLETED")

print()

priority_order = {
    "HIGH": 1,
    "MEDIUM": 2,
    "LOW": 3
}

task_list.sort(key=lambda task: (priority_order[task["priority"]], -task["due_date"].timestamp()))

while True:
    print("----- TASK MENU -----")
    print("1. View tasks")
    print("2. Mark a task as completed")
    print("3. Edit a task")
    print("4. Delete a task")
    print("5. Exit")

    choice = input("Choose an option: ")

    if choice == "1":
        print()
        print("----- CURRENT TASKS -----")
        sort_tasks()
        for number, task in enumerate(task_list, 1):
            status = "Completed" if task["completed"] else "Not Completed"

            print(number,".",task["name"],"|",task["priority"],"| Due:",task["due_date"].strftime("%m/%d/%Y"),"|",task["completion_time"],"hours |",status)

        print()

    elif choice == "2":
        print()
        for number, task in enumerate(task_list, 1):
            print(number, ".", task["name"])

        try:
            number = int(input("Which task did you complete? (Please enter the  number that corresponds to the task.)"))

            if 1 <= number <= len(task_list):
                task_list[number - 1]["completed"] = True
                sort_tasks()
                print("Task marked as completed!")
            else:
                print("Please enter a valid task number.")

        except ValueError:
            print("Please enter a number.")

        print()

    elif choice == "3":
        print()
        for number, task in enumerate (task_list, 1):
            print(number, ".", task["name"])

        try:
            number = int(input("Which task would you like to edit? (Please enter the  number that corresponds to the task.): "))
            if 1 <= number <= len(task_list):
                task = task_list[number - 1]

                new_name = input("Enter the new task name or press Enter to keep it: ")
                if new_name != "":
                    task["name"] = new_name

                new_priority = input("Enter the new priority (High, Medium, or Low) or press Enter to keep it: ").lower()

                if new_priority == "high" or new_priority == "h":
                    task["priority"] = "HIGH"
                elif new_priority == "medium" or new_priority == "m":
                    task["priority"] = "MEDIUM"
                elif new_priority == "low" or new_priority == "l":
                    task["priority"] = "LOW"
                new_date = input("Enter the new due date (mm/dd/yyyy) or press Enter to keep it: ")

                if new_date != "":
                    try:
                        task["due_date"] = datetime.datetime.strptime(new_date, "%m/%d/%Y")
                    except ValueError:
                        print("Invalid date. The old data was kept. Please enter a valid date in the mm/dd/yyyy format.")

                new_time = input( "Enter the new estimated completion time, or press Enter to keep it: ")

                if new_time != "":
                    try:
                        task["completion_time"] = float(new_time)
                    except ValueError:
                        print("Invalid time. The old time was kept.")
                sort_tasks()
                print("Task updated!")
            else:
                print("Please enter a valid task number.")

        except ValueError:
            print("Please enter a number.")

        print()

    elif choice == "4":
        print()

        for number, task in enumerate(task_list, 1):
            print(number, ".", task["name"])

        try:
            number = int(input("Which task would you like to delete? (Please enter the  number that corresponds to the task.)"))

            if 1 <= number <= len(task_list):
                deleted_task = task_list.pop(number - 1)
                print("'" + deleted_task["name"] + "' was deleted.")
            else:
                print("Please enter a valid task number.")

        except ValueError:
            print("Please enter a number.")

        print()

    elif choice == "5":
        print("Goodbye!")
        break

    else:
        print("Please choose an option from 1 to 5.")
        print()

#import JSON
#data_to_save = {"username": "Alex", "high_score": 2500, "inventory": ["sword", "shield"]}
# Saving the data
    #with open("save_data.json", "w") as file:
#json.dump(data_to_save, file)
# Reading it back next time the program runs
    #try:
        #with open("save_data.json", "r") as file:
        #loaded_data = json.load(file)
#print(loaded_data["username"])  # Outputs: Alex
    #except FileNotFoundError:
#print("No save file found. Starting fresh!")

# Writing to a text file
    #with open("log.txt", "w", encoding="utf-8") as file:
    #file.write("User logged in at 10:00 AM\n")
#file.write("Session completed successfully.\n")

# Reading it back
    #with open("log.txt", "r", encoding="utf-8") as file:
    #content = file.read()
#print(content)


#####3. The Automatic Way: Saving Safely on Sudden Exit (atexit)
#import atexit
#import JSON

#app_data = {"score": 0}

#def save_on_close():
    #with open("autosave.json", "w") as file:
        #json.dump(app_data, file)
    #print("Data safely autosaved before closing!")

# Register the exit handler
#atexit.register(save_on_close)

# Simulate your program running
#app_data["score"] = 500
#print("Program is running... closing now.")
# As the script ends here, save_on_close() is automatically called

