import datetime

task_list = []
print("Enter your tasks: ")
print("Type 'done' when you are finished.")
print()

while True:
    tasks = input("What tasks do you have to complete?: ")
    if tasks.lower() == 'done':
        break
    task = {
        "name": tasks.strip(),
        "priority": "",
        "due_date": None,
        "completion_time": 0,
        "completed": False
        }
    task_list.append(task)
    print()
    print("Tasks:", [task["name"] for task in task_list])
    print()

    for task in task_list:
        priority = input(
            "What is the priority of '" + task["name"] +
         "'? Enter High, Medium, or Low: "
       ).lower()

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


workload_list = []
while True:
    workloads = input("Please state the tasks' priority level of 'High', 'Medium', or 'Low'. "
                      "The task you entered first is the first workload level you are going \nto enter first and so on. "
                      "(acceptable inputs include 'high' or 'h', etc. please enter and type 'done' when finished): "
                      "")
    if workloads.lower() == 'done':
        break
    elif workloads.lower() == "high" or "medium" or "low" or "h"or "m" or "l":
        workload_list.append(workloads.upper())
    else:
        print("Please enter a correct priority level!")
        print()
    print("Workloads: ", workload_list)
    print()

date_list = []
while True:
    print()
    dates = input("Please state the tasks' due dates. The task you entered first is the first priority you are going "
                  "\nto enter first and so on.(please use the 'mm/dd/yyyy' format. please enter and type "
                  "'done' when finished): ")
    if dates.lower() == 'done':
        break
    else:
        date_list.append(dates)
# Source - https://stackoverflow.com/a/73140160
    sortedDates = sorted([datetime.datetime.strptime(item, '%m/%d/%Y') for item in date_list])
    [item.strftime('%m/%d/%Y') for item in sortedDates]

    print("Dates: ", sortedDates)
    print()

together = zip(task_list, workload_list, sortedDates)
print("Together: ", list(together))

for tasks, workloads, dates in zip(task_list, workload_list, date_list):
    print(f"The task ({tasks.strip()}) has a {workloads.upper()}-level workload that is due on {dates}")

#                                       Things to Add / Fix
# try to limit the amount of priorities the user can enter to the number of tasks that the user enters initially.
# auto sort based on priority and date then give the user a planner and way to solve everything timely.
