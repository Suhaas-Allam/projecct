task_list = []
while True:
    tasks = input("What tasks do you have to complete? (fill this out with a list separated by commas, and please enter "
                  "and type 'done' when finished): ")
    print()
    if tasks.lower() == 'done':
        break
    task_list = tasks.split(",")
    print("Tasks: ", task_list)
    print()

priority_list = []
while True:
    priorities = input("Please state the tasks' priority level of 'High', 'Medium', or 'Low'. "
                      "The task you entered first is the first priority you are going \nto enter first and so on. "
                      "(acceptable inputs include 'high' or 'h', etc. please enter and type 'done' when finished): "
                      "")
    print()
    if priorities.lower() == 'done':
        break
    elif priorities.lower() == "high" or "medium" or "low" or "h"or "m" or "l":
        priority_list.append(priorities.upper())
    else:
        print("Please enter a correct priority level!")
        print()

date_list = []
while True:
    dates = input("Please state the tasks' due dates. The task you entered first is the first priority you are going "
                  "\nto enter first and so on.(please use the 'dd/mm/yyyy' format. please enter and type "
                  "'done' when finished): ")
    print()
    if dates.lower() == 'done':
        break
    elif dates() == "high" or "medium" or "low" or "h"or "m" or "l":
        date_list.append(dates)
    else:
        print("Please enter a correct priority level!")
        print()

print("Priorities: ", priority_list)
print()
together = zip(task_list, priority_list, date_list)
print("Together: ", list(together))

#                                       Things to Add / Fix
# if the user wants to input their tasks in a list separated by tasks, then take that string and split it into
# individual tasks and make a list. done
# fix the 'done' for priorities. done
# figure out what to do after getting the double list of tasks and priorities (how to sort, if i want to sort by extra
# things too etc)
# try to limit the amount of priorities the user can enter to the number of tasks that the user enters initially.
# auto sort based on priority and date then give the user a planner and way to solve everything.
