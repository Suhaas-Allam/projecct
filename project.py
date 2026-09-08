task_list = []
while True:
    tasks = input("What tasks do you have to complete? (fill this out with a list separated by commas, and please enter "
                  "and type 'done' when finished): ")

    if tasks.lower() == 'done':
        break
    task_list = tasks.split(",")
    print("Tasks: ", task_list)
    print()

priority_list = []
while True:
    priorites = input("Please state the tasks' priority level of 'High', 'Medium', or 'Low'. "
                      "The task you entered first is the first priority you are going \nto enter first and so on. "
                      "(fill this out with a list separated by commas, and please enter and type 'done' when finished): "
                      "")

    if priorites.lower() == "high" or "medium" or "low" or "h"or "m" or "l":
        priority_list.append(priorites.upper())
    elif priorites.lower() == 'done':
        break
    else:
        print("Please enter a correct priority level!")

print("Priorities: ", priority_list)
together = zip(task_list, priority_list)
print("Together: ", list(together))

#                                       Things to Add / Fix
# if the user wants to input their tasks in a list separated by tasks, then take that string and split it into
# individual tasks and make a list.
# fix the 'done' for priorities.
# figure out what to do after getting the double list of tasks and priorities (how to sort, if i want to sort by extra
# things too etc)
# try to limit the amount of priorities the user can enter to the number of tasks that the user enters initially.
