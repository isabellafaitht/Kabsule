extends Node

# --- Time  ---
var start_hour: int = 6
var end_hour: int = 22
var real_seconds_per_tick: float = 7
var game_minutes_per_tick: int = 10 

# --- Global States ---
var current_total_minutes: int = 0
var time_accumulator: float = 0.0
var is_clock_running: bool = false
var current_day: int = 1
var current_lecture_room: String = ""

# For Stress Bar
signal stress_changed(new_value)
var current_stress: int = 0
var max_stress: int = 5
signal stress_max_reached
var coffee_drunk_today: int = 0
const MAX_COFFEE_LIMIT = 3


# SCHEDULE 1: "1st Year" (Day 1 - 14)
var schedule_y1 = {
	"Mon": ["9AM - 11AM || ITC 201", "12PM - 2PM || CCL 302", "2PM - 4PM || ITC 404"],
	"Tue": ["VACANT", "12AM - 2PM || CCL 202", "3PM - 5PM || ITC 403"],
	"Wed": ["VACANT", "VACANT", "VACANT"],
	"Thu": ["VACANT", "11AM - 1PM || ITC 401", "VACANT"],
	"Fri": ["10AM - 12PM || ITC 402", "VACANT", "VACANT"]
}
# SCHEDULE 2: "2nd Year" (Day 15 - 34)
var schedule_y2 = {
	"Mon": ["9AM - 11AM || DIET202", "1PM - 3PM || DIET301", "3PM - 5PM || LAB01"],
	"Tue": ["10AM - 12PM || DIET203", "VACANT", "4PM - 6PM || DIET204"],
	"Wed": ["VACANT", "12PM - 2PM || DIET302", "VACANT"],
	"Thu": ["VACANT", "1PM - 3PM || LAB04", "3PM - 5PM || DIET303"],
	"Fri": ["VACANT", "VACANT", "VACANT"]
}

# SCHEDULE 3: "3rd Year" (Day 36+)
var schedule_y3 = {	
	"Mon": ["9AM - 11AM || ES201", "1PM - 3PM || ES302", "3PM - 5PM || ES103"],
	"Tue": ["VACANT", "VACANT", "VACANT"],
	"Wed": ["8AM - 11AM || ES303", "12PM - 2PM || ES401", "VACANT"],
	"Thu": ["9AM - 11AM || ES301", "VACANT", "3PM - 5PM || ES101"],
	"Fri": ["9AM - 12AM || ES403", "VACANT", "VACANT"]
}

#SCHEDULEL 4: "4th Year" Day 57+
var schedule_y4 = {	
	"Mon": ["9AM - 11AM || ES201", "1PM - 3PM || ES302", "3PM - 5PM || ES103"],
	"Tue": ["VACANT", "VACANT", "VACANT"],
	"Wed": ["8AM - 11AM || ES303", "12PM - 2PM || ES401", "VACANT"],
	"Thu": ["9AM - 11AM || ES301", "VACANT", "3PM - 5PM || ES101"],
	"Fri": ["9AM - 12AM || ES403", "VACANT", "VACANT"]
}
# 2. Random Pools (For the 4th slot & Weekends)
var weekday_random_pool: Array[String] = [
	"Clean the Dorm", "Meet 10 Students", 
	"Help the Janitor", "Water the Plants", "Clean the Hallway", "Call Parents"
]

var weekend_pool: Array[String] = [
	"Roam Outside", "Clean the Kitchen", "Visit the Mall", "Watch a Movie",
	"Do Laundry", "Play Video Games", "Go for a Jog", "Buy Groceries", "Sleep In"
]

# 3. History & State
var task_history: Dictionary = {}
var todays_tasks: Array[String] = []
var completed_tasks: Array[String] = []

func _ready() -> void:
	current_total_minutes = start_hour * 60
	generate_daily_tasks() 

#FOR TASKS
func complete_task_by_keyword(keyword: String) -> void:
	for task_str in todays_tasks:
		if keyword in task_str:
			complete_task(task_str)
			return
	
	print("Tried to complete task with keyword '", keyword, "', but it's not in today's schedule.")

func _process(delta: float) -> void:
	if not is_clock_running: return
	time_accumulator += delta
	if time_accumulator >= real_seconds_per_tick:
		time_accumulator -= real_seconds_per_tick
		advance_time()

func advance_time() -> void:
	current_total_minutes += game_minutes_per_tick
	if current_total_minutes >= end_hour * 60:
		current_total_minutes = end_hour * 60
		is_clock_running = false
		print("Day Ended") #FOR DEBUGGING

func start_next_day() -> void:
	current_day += 1
	current_total_minutes = start_hour * 60
	is_clock_running = true
	time_accumulator = 0.0
	completed_tasks.clear()
	generate_daily_tasks()
	print("New Day Started: ", current_day) #FOR DEBUGGING
	# For Stress
	coffee_drunk_today = 0
	current_stress = 0
	print("New day started! Coffee limit reset.")

# --- THE MODIFIED GENERATOR ---
func generate_daily_tasks() -> void:
	var day_name = get_weekday_name()
	todays_tasks.clear()
	
	# --- 1. DETERMINE WHICH SCHEDULE TO USE ---
	var current_active_schedule = {}
	
	if current_day >= 57:
		current_active_schedule = schedule_y4
	elif current_day >= 36:       	
		current_active_schedule = schedule_y3
	elif current_day >= 15:     
		current_active_schedule = schedule_y2
	else:                       
		current_active_schedule = schedule_y1

	# --- 2. GENERATE TASKS ---
	
	# WEEKEND LOGIC (Remains Random)
	if day_name == "Saturday" or day_name == "Sunday":
		var pool = weekend_pool.duplicate()
		pool.shuffle()
		for i in range(4):
			if i < pool.size():
				todays_tasks.append(pool[i])
			else:
				todays_tasks.append("Relax")
				
	# WEEKDAY LOGIC (Uses the Selected Schedule)
	else:
		# Use 'current_active_schedule' instead of 'fixed_schedule'
		if current_active_schedule.has(day_name):
			todays_tasks.append_array(current_active_schedule[day_name])
		else:
			# Fallback
			todays_tasks.append("Attend Classes")
			todays_tasks.append("Study")
			todays_tasks.append("Lunch")
			
		# Add 1 Random Task
		var random_task = get_valid_random_task(weekday_random_pool)
		todays_tasks.append(random_task)
# Helper to find a random task that obeys the 7-day cooldown
func get_valid_random_task(pool: Array) -> String:
	pool.shuffle()
	
	for task in pool:
		# Check Cooldown
		if task_history.has(task):
			var last_used = task_history[task]
			if (current_day - last_used) < 7:
				continue # Skip recent tasks
		
		# Found a valid one!
		task_history[task] = current_day # Mark used
		return task
		
	return "Relax" # Fallback if all tasks are on cooldown

func complete_task(task_name: String) -> void:
	if task_name in todays_tasks:	
		if not task_name in completed_tasks:
			completed_tasks.append(task_name)
			print("Task Completed: ", task_name)

# --- Helpers ---
func get_day_name() -> String:
	return "Day " + str(current_day)

func get_weekday_name() -> String:
	var days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
	return days[(current_day - 1) % 7]
	
func _input(event):
	# Detect any touch on the screen
	if event is InputEventScreenTouch:
		if event.pressed:
			# Manually trigger the ui_accept action
			Input.action_press("ui_accept")
		else:
			# Release the action when finger is lifted
			Input.action_release("ui_accept")
			
# FOR STRESS METER
func increase_stress():
	if current_stress < max_stress:
		current_stress += 1
		stress_changed.emit(current_stress)
		print("Stress increased! Current level: ", current_stress)
		
		if is_burned_out():
			print("WARNING: Max stress reached. Student cannot interact with minigames.")
			
			# Check if we just hit the limit
	if current_stress == max_stress:
		stress_max_reached.emit() # <--- Trigger the signal here
		print("Burnout! Cue screen shake.")

func reset_stress():
	current_stress = 0
	stress_changed.emit(current_stress)

# Returns TRUE if the bar is full (5/5), meaning 0 empty bars left.
func is_burned_out() -> bool:
	return current_stress >= max_stress

# NEW FUNCTION: Call this to reduce stress
func decrease_stress(amount: int):
	current_stress -= amount
	if current_stress < 0:
		current_stress = 0
	
	stress_changed.emit(current_stress)
	print("Stress decreased. Current level: ", current_stress)
