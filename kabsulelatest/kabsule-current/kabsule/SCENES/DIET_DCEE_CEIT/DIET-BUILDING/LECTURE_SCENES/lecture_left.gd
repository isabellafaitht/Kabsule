extends Node2D

# --- Configuration ---
@export var pan_duration: float = 40.0    # Duration in seconds
@export var dialogue_speed: float = 0.03
var active_queue: Array = []
signal lecture_started
signal lecture_finished

var type_tween: Tween

# --- Nodes ---
@onready var camera = $Camera2D
@onready var cam_start = $CamStart
@onready var cam_end = $CamEnd
@onready var dialogue_box = $CanvasLayer/DialogueBox
@onready var text_label = $CanvasLayer/DialogueBox/RichTextLabel
@onready var background_sprite = $Sprite2D 
@onready var option_list = $CanvasLayer/DialogueBox/OptionList

# --- State ---
var is_waiting_for_choice: bool = false
var current_line_index: int = 0
var is_dialogue_active: bool = false
var is_typing: bool = false

# --- SCENE MAPPING ---
# MAP THE ROOM CODE -> TO THE ACTUAL .TSCN FILE
var room_scene_map = {
	"DIET202": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET202.tscn",
	"DIET301": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET301.tscn",
	"DIET203": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET203.tscn",
	"DIET204": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET204.tscn",
	"DIET302": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET302.tscn",
	"DIET303": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET303.tscn",
	"DEFAULT": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"
}

var prof_scene_map = {
	"DIET202": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn",
	"DIET301": "res://CHARACTERS/PROF/TEACHER-ITC404.tscn",
	"DIET203": "res://CHARACTERS/PROF/TEACHER-ITC403.tscn",
	"DIET204": "res://CHARACTERS/PROF/TEACHER-ITC401.tscn",
	"DIET302": "res://CHARACTERS/PROF/TEACHER-ITC402.tscn",
	"DIET303": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn",
	"DEFAULT": "res://SCENES/Characters/Professors/Prof_Generic.tscn"
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []
var dialogue_library = {
"DIET202_Day15": [
	{ "text": "Prof: Good morning. Welcome to Data Structures and Algorithms." },
	{ "text": "Prof: Up until now, you have learned *how* to write code. In this class, you will learn how to write code that is *fast*." },
	{ "text": "Prof: Imagine a library where the books are just thrown into a pile on the floor. Finding one specific book would take hours." },
	{ "text": "Prof: That is your code without Data Structures. Functional, but messy and slow." },
	{ "text": "Prof: We use structures like Arrays, Linked Lists, Stacks, and Queues to organize data" },
	{ 
		"text": "Prof: ...so the computer can find it instantly.",
		"options": [
			{ 
				"label": "So it's about speed?", 
				"response_text": "Prof: Precisely. It is about Time Complexity. How fast can you solve a problem as the data grows?" 
			},
			{ 
				"label": "Is this difficult?", 
				"response_text": "Prof: It requires a different way of thinking. You stop worrying about syntax and start worrying about logic." 
			}
		]
	},
	{ "text": "Prof: We will start next week with the most basic structure: The Array." },
	{ "text": "Prof: For your assignment, I want you to look at how a stack of plates works in a cafeteria. That is a data structure, too." },
	{ "text": "Prof: Class dismissed. Think efficiently." }
],
"DIET301_Day15": [
	{ "text": "Prof: Welcome to Web Systems and Technologies. Please, find a seat." },
	{ "text": "Prof: Many of you have written HTML before. You know how to make a page look good." },
	{ "text": "Prof: But this class is not about 'Sites'. It is about 'Systems'. We are moving from static files to dynamic applications." },
	{ "text": "Prof: The core of everything we will do rests on one concept: The Client-Server Architecture." },
	{ "text": "Prof: When you click a button on Facebook, your browser (The Client) sends a 'Request'." },
	{ 
		"text": "Prof: Who answers that request?",
		"options": [
			{ 
				"label": " The Internet?", 
				"response_text": "Prof: Too vague. The Internet is the road. We are looking for the destination." 
			},
			{ 
				"label": "The Server.", 
				"response_text": "Prof: Correct. A powerful computer somewhere in the world processes your input and sends back a 'Response'." 
			}
		]
	},
	{ "text": "Prof: Frontend, Backend, and Database. These are the three pillars we will master." },
	{ "text": "Prof: By the end of this semester, you won't just be designing pages. You will be engineering the logic behind them." },
	{ "text": "Prof: Class dismissed." }
],
"DIET203_Day16": [
	{ "text": "Prof: Good day Everyone, welcome to our course: Art Appreciation. " },
	{ "text": "Prof: Well, I know what all of you are thinking." },
	{ "text": "Prof: 'I am a computer student. Why do I need to look at paintings?'" },
	{ "text": "Prof: You deal in logic. True or False. 1 or 0. But the human experience is not binary. It is messy." },
	{ "text": "Prof: Let me ask you a question that divides the art world. If I tape a banana to a wall and call it 'The Comedian'," },
	{ 
		"text": "Prof: ...is that Art?",
		"options": [
			{ 
				"label": "No, it's just a banana.", 
				"response_text": "Prof: A valid reaction! But it sold for $120,000. It made people angry. It made them talk. If it provokes emotion, is it not Art?" 
			},
			{ 
				"label": "Yes, context matters.", 
				"response_text": "Prof: Precisely. The skill wasn't in the taping; the art was in the *idea*. We call this Conceptual Art." 
			}
		]
	},
	{ "text": "Prof: In this class, we will move past 'I like it' or 'It looks real'." },
	{ "text": "Prof: We will learn to read the visual language of line, color, and form to understand what the artist is actually screaming at us." },
	{ "text": "Prof: Class dismissed. Enjoy the rest of the day." }
],
"DIET204_Day16": [
	{ "text": "Prof: Good morning. Today we merge two worlds: Algebra and Geometry." },
	{ "text": "Prof: For centuries, these were separate subjects. You calculated with numbers (Algebra) or you drew shapes (Geometry)." },
	{ "text": "Prof: That changed in the 17th century thanks to René Descartes. Legend says he invented this subject while lying in bed, watching a fly crawl on the ceiling." },
	{ "text": "Prof: He realized he could describe the fly's exact location using just two numbers—its distance from two walls." },
	{ 
		"text": "Prof: What do we call those numbers today?",
		"options": [
			{ 
				"label": "Coordinates (x, y).", 
				"response_text": "Prof: Correct. The Cartesian Coordinate System. It allows us to turn shapes into numbers." 
			},
			{ 
				"label": "Variables (a, b).", 
				"response_text": "Prof: Close, but 'Variables' are for Algebra. In this specific spatial context, we call them 'Coordinates'." 
			}
		]
	},
	{ "text": "Prof: This is the power of Analytic Geometry. A circle is no longer just a drawing. It is the equation 'x² + y² = r²'." },
	{ "text": "Prof: Why does this matter to you? Because every video game character, every 3D model, and every pixel on your screen is just a coordinate in a system." },
	{ "text": "Prof: See you next week class. Class dismissed." }
],
"DIET302_Day16": [
	{ "text": "Prof: Welcome to Understanding the Self. It sounds like an easy subject, doesn't it? You think you know who you are." },
	{ "text": "Prof: But we often spend years studying history and science without ever really studying the person looking back in the mirror." },
	{ "text": "Prof: Let's start with a puzzle from Ancient Greece called 'The Ship of Theseus'." },
	{ "text": "Prof: Imagine a famous wooden ship. Over the years, every single plank of wood rots and is replaced by a new one." },
	{ 
		"text": "Prof: When the last plank is changed, is it still the same ship?",
		"options": [
			{ 
				"label": "Yes, it has the same history.", 
				"response_text": "Prof: That is the argument for Continuity. You believe identity is a timeline, not just physical material." 
			},
			{ 
				"label": "No, it is a new object.", 
				"response_text": "Prof: A strict Materialist view. If the physical parts are different, the object is different. But then... what happened to the 'original'?" 
			}
		]
	},
	{ "text": "Prof: Now apply this to yourself. Biologically, your cells die and regenerate constantly. You are physically not the same person you were seven years ago." },
	{ "text": "Prof: So what makes you... 'You'? Is it your body? Your memories? Or something deeper, like a Soul?" },
	{ "text": "Prof: I would like all of you to ponder on that. Class dismissed." }
],
"DIET303_Day18": [
	{ "text": "Prof: Welcome, everyone! It is wonderful to see so many bright faces today." },
	{ "text": "Prof: In your other classes, you learn *how* to build technology. In this class, we ask *what* that technology does to us as humans." },
	{ "text": "Prof: There is a famous saying: 'We shape our tools, and thereafter our tools shape us.'" },
	{ "text": "Prof: Think about the invention of the wheel, or the printing press. They didn't just change how we work; they changed how we live, think, and interact." },
	{ "text": "Prof: Let's look at something modern. Social Media was built to connect people." },
	{ 
		"text": "Prof: ...but has it actually made us closer?",
		"options": [
			{ 
				"label": "Yes, we are connected.", 
				"response_text": "Prof: Technically true! We can talk to anyone instantly. But are those connections deep, or are they just digital noise?" 
			},
			{ 
				"label": "No, we are more lonely.", 
				"response_text": "Prof: A valid observation. We have thousands of 'friends' online, yet many people feel more isolated than ever. That is the paradox." 
			}
		]
	},
	{ "text": "Prof: Science does not exist in a bubble. Every invention—from nuclear energy to genetic editing—has consequences that ripple through society." },
	{ "text": "Prof: Our job is to make sure that as we move forward, we don't leave our humanity behind." },
	{ "text": "Prof: Class dismissed. Go out and explore the world!" }
],
"DIET202_Day22": [
	{ "text": "Prof: Last meeting, we discussed efficiency. Today, we see it in action." },
	{ "text": "Prof: Let's compare two ways to store a list of numbers: The **Array** and the **Linked List**." },
	{ "text": "Prof: An Array is like a row of houses on a single street. They are sitting right next to each other in memory." },
	{ "text": "Prof: Because they are in a perfect row, the computer can do simple math to jump to any index instantly." },
	{ 
		"text": "Prof: But... what is the flaw?",
		"options": [
			{ 
				"label": "It takes too much space.", 
				"response_text": "Prof: Not necessarily. The space is efficient. The problem is flexibility." 
			},
			{ 
				"label": "Inserting items is hard.", 
				"response_text": "Prof: Exactly. If you want to put a new house between #2 and #3, you have to move every single house down the block to make room. That is slow." 
			}
		]
	},
	{ "text": "Prof: This is where the **Linked List** shines. It is like a scavenger hunt. The data is scattered all over memory." },
	{ "text": "Prof: Item 1 holds a map (a Pointer) to Item 2. Item 2 points to Item 3. To insert a new item, you just change the map. No moving required." },
	{ "text": "Prof: Arrays are fast to read, but slow to change. Linked Lists are slow to read, but fast to change." },
	{ "text": "Prof: Prepare for a quiz next week. Class dismissed." }
],
"DIET301_Day22": [
	{"text": "Prof: Good day, class."},
	{"text": "Prof: We discussed how the Client asks and the Server answers. Today, we divide the work." },
	{ "text": "Prof: In Web Systems, we split development into two distinct worlds: The Frontend and The Backend." },
	{ "text": "Prof: The Frontend is what the user sees. It is the paint, the buttons, the animations. It runs in your browser." },
	{ "text": "Prof: The Backend is what the user needs. It is the logic, the security, and the database. It runs on the server." },
	{"text" : "Prof: Imagine you are logging into a bank website. You type your password. "},
	{ 
		"text": "Prof: Which side should check if that password is correct?",
		"options": [
			{ 
				"label": "The Frontend (Browser).", 
				"response_text": "Prof: Nice Guess, but no. If the browser checks it, a hacker can just 'Inspect Element' and see the correct password. Dangerous." 
			},
			{ 
				"label": "The Backend (Server).", 
				"response_text": "Prof: Correct. The data is sent to the secure server, checked against the database, and only a 'Yes' or 'No' is sent back." 
			}
		]
	},
	{ "text": "Prof: This is the golden rule: Never trust the Client. The Frontend is for presentation; the Backend is for the system." },
	{ "text": "Prof: A 'Full Stack' developer is someone who masters both." },
	{ "text": "Prof: Class dismissed. See you next week." }
],
"DIET203_Day23": [
	{ "text": "Prof: Welcome back. Last meeting, we discussed the 'Idea' of art. Today, we discuss the 'Feeling'." },
	{ "text": "Prof: To understand a painting, you must learn its vocabulary. Not words, but Line, Shape, Color, and Texture." },
	{ "text": "Prof: These elements speak directly to the subconscious. They bypass the brain and hit the gut." },
	{"text": "Prof: Consider the color Red. If you walk into a room painted entirely in vibrant crimson,"},
	{ 
		"text": "Prof: What is your immediate physical reaction?",
		"options": [
			{ 
				"label": "It is just a wavelength of light.", 
				"response_text": "Prof: A very scientific answer, and completely useless to an artist. We do not paint with physics; we paint with emotion." 
			},
			{ 
				"label": "It feels intense, maybe angry.", 
				"response_text": "Prof: Precisely. It raises your blood pressure. It screams of passion, danger, and vitality. It demands attention." 
			}
		]
	},
	{ "text": "Prof: This is the power of 'Composition'. An artist controls where you look and how you feel, simply by placing a heavy color next to a light one." },
	{ "text": "Prof: Most people only 'look' at the world—they identify objects to avoid bumping into them." },
	{ "text": "Prof: An artist 'sees' the world—the interplay of light, the weight of a shadow, the texture of reality." },
	{ "text": "Prof: Class dismissed. See you next week for our last lesson." }
],
"DIET204_Day23": [
	{"text": "Prof: Welcome back to our class."},
	{ "text": "Prof: Last time, we learned how to locate a single point using coordinates." },
	{ "text": "Prof: Today, we tackle the most common calculation in game development: Distance." },
	{ "text": "Prof: Whether you are checking if a bullet hit a target or if a player is close enough to open a door," },
	{ "text": "Prof: You are asking the same question: 'How far is Point A from Point B?'"},
	{ "text": "Prof: To find this, we simply borrow from the Greeks. We draw a right triangle between the two points and calculate the hypotenuse." },
	{ "text": "Prof: So remember: The Distance Formula is nothing to be afraid of. It is just the Pythagorean Theorem (a² + b² = c²) adapted for a grid." },
	{ "text": "Prof: Class dismissed." }
],
"DIET302_Day24": [
	{"text": "Prof: Good day, Everyone."},
	{ "text": "Prof: Welcome back. Last time, we questioned if you are the same person you were in the past." },
	{ "text": "Prof: Today, we question if you are the person you think you are right now." },
	{ "text": "Prof: There is a famous concept in sociology called 'The Looking-Glass Self'. It suggests that we are not islands." },
	{ "text": "Prof: Instead, we are like mirrors reflecting each other." },
	{"text": "Prof: I do not define myself by what *I* think. I define myself by what I think *you* think of me."},
	{ "text": "Prof: Think about it. You act differently with your parents than you do with your friends. Which version is the 'real' you?" },
	{ "text": "Prof: The answer is likely all of them—or none of them. We are constantly building our identity based on the reactions of the people around us." },
	{ "text": "Prof: Hope you learned something, everyone. Class Dismissed." }
],
"DIET303_Day25": [
	{ "text": "Prof: Welcome back. Last time, we discussed how tools shape us. Today, we look at how technology changes who is in charge." },
	{ "text": "Prof: Before the year 1440, if you wanted a book, a monk had to hand-write it for you."},
	{"text": "Prof: Books were rare, expensive, and controlled by the powerful."},
	{ "text": "Prof: Then, Johannes Gutenberg invented the movable type printing press."},
	{"text": "Prof: Suddenly, we could make thousands of copies of a single idea." },
	{ "text": "Prof: This simple machine caused revolutions, wars, and the birth of modern science." },
	{ "text": "Prof: Today, we have the Internet—the Printing Press on demand. But ask yourself: Does it make us smarter, or just louder?" },
	{ "text": "Prof: Ponder how much the Internet influences us as individuals." },
	{"text" : "Prof: Class Dismissed. See you next week."}
],
"DIET202_Day29": [
	{"text": "Prof: Good day, Class!"},
	{"text": "Prof: Did you prepare for our quiz today?"},
	{"text": "Prof: I hope you studied the last few topics we discussed."},
	{"text": "Prof: Goodluck, Class."}
],
"DIET301_Day29": [
		{"text": "(The room is quiet. No class is currently in session.)"},
		{"text": "(I guess there is no classes today.)"},
		{"text": "(Whew, I thought there will be quiz today.)"}
],
"DIET203_Day30": [
	{ "text": "Prof: Welcome back. Last time, we discussed the 'Idea' behind art." },
	{ "text": "Prof: Today, we discuss the 'Feeling'. To understand art, you must learn its vocabulary: Line, Shape, and Color." },
	{ "text": "Prof: These elements speak directly to your subconscious. They bypass your logical brain and hit your gut." },
	{ "text": "Prof: Take the color Red, for example. It is not just a visual choice. It is a physical trigger." },
	{ "text": "Prof: When you see bright red, your heart rate actually speeds up. It screams of passion, danger, and vitality." },
	{ "text": "Prof: Artists use this. We do not choose colors just because they match; we choose them to manipulate how the viewer feels." },
	{ "text": "Prof: Most people just 'look' at the world to identify objects. I want you to learn to 'see'—to notice the light, the shadows, and the emotions hidden in them." },
	{ "text": "Prof: Thank you, everyone. See you next time." }
],
"DIET204_Day30" : [
	{ "text": "Prof: Welcome back. Last time, we learned how to measure the total distance between two points." },
	{ "text": "Prof: Today, we solve a different problem: Finding the exact middle." },
	{ "text": "Prof: In geometry, there is the 'Midpoint'. And the math is actually simpler than the Distance Formula." },
	{ "text": "Prof: To find the middle, you simply find the Average." },
	{ "text": "Prof: You add the two X coordinates and divide by two. You add the two Y coordinates and divide by two." },
	{ "text": "Prof: (x1 + x2) / 2. It is the mathematical equivalent of finding the midpoint." },
	{ "text": "Prof: Hope you learned something class."},
	{ "text": "Prof: That will be it for our course. See you next time, everyone." }
],
"DIET302_Day31": [
	{ "text": "Prof: Welcome back. We have talked about your body and your social image." },
	{ "text": "Prof: Today, we look inward, at the conflict happening inside your own mind." },
	{ "text": "Prof: Sigmund Freud famously compared the human mind to an iceberg. What you see on the surface is only a tiny fraction of who you are." },
	{ "text": "Prof: He argued that the Self is actually divided into three parts that are constantly fighting each other." },
	{ "text": "Prof: First is the **Id**. This is your wild, animal side. It wants pleasure, food, and sleep—and it wants them *now*." },
	{ "text": "Prof: Second is the **Superego**. This is your conscience. It is the strict voice of society telling you what is right, wrong, and moral." },
	{ "text": "Prof: And caught in the middle is the **Ego**. That is 'You'. Your job is to be the referee, trying to balance the wild desires of the Id with the strict rules of the Superego." },
	{ "text": "Prof: So if you ever feel torn between doing what you *want* and doing what you *should*, know that it is not a bug. It is the fundamental structure of the human psyche." },
	{ "text": "Prof: And I'll be leaving everyone with that final lesson. See you around, everyone!" }
],
"DIET303_Day32": [
	{ "text": "Prof: Welcome back. Last time, we discussed how the Printing Press democratized knowledge." },
	{ "text": "Prof: Today, we move to the next great shift: The Industrial Revolution." },
	{ "text": "Prof: Before the steam engine, humans worked with the rhythm of nature. You worked when the sun was up. You rested when it was down." },
	{ "text": "Prof: But when we invented machines powered by coal and fire, we broke that rhythm. Machines do not get tired. Machines do not sleep." },
	{ "text": "Prof: To keep up with them, we had to invent a new master: The Clock." },
	{ "text": "Prof: Suddenly, life wasn't about the season or the harvest. It was about the 'Shift'. It was about 'Efficiency'." },
	{ "text": "Prof: As you go about your day, notice how often you look at the time. Ask yourself: Are you managing the clock, or is the clock managing you?" },
	{ "text": "Prof: And that will be it for our class. Goodluck on you Finals, everyone!." }
],
"DIET302_Day57": [
	{ "text": "Prof: Welcome to Information Assurance and Security. I am here to teach you how to protect systems, networks, and data." },
	{ "text": "Prof: To learn defense, you must understand offense. We will simulate attacks in this class." },
	{ "text": "Prof: However, let me be very clear about the 'Golden Rule': **Never touch a system you do not own or have written permission to test.**" },
	{ "text": "Prof: Scanning the school network is not 'practice'. It is a crime. We will use isolated Virtual Machines for all our labs." },
	{ "text": "Prof: If you can follow that rule, we will get along fine. Welcome to the White Hat community." },
	{"text": "Prof: Class Dismissed, everyone."}
],
"DIET302_Day64": [
	{ "text": "Prof: Good morning. Today, we define what 'Security' actually means. We use the *CIA Triad*: Confidentiality, Integrity, and Availability." },
	{ "text": "Prof: Confidentiality means only authorized people can read the data. **Availability** means the data is accessible when needed." },
	{"text" : "Prof: Integrity is often misunderstood. If a hacker intercepts an email and changes the content from 'Yes' to 'No',"},
	{ 
		"text": "Prof: Which principle is violated?",
		"options": [
			{ 
				"label": "Confidentiality.", 
				"response_text": "Prof: No. Confidentiality was broken because they *saw* it, but the change itself is an attack on Integrity." 
			},
			{ 
				"label": "Integrity.", 
				"response_text": "Prof: Correct. Integrity ensures the data has not been altered or tampered with by unauthorized users." 
			}
		]
	},
	{ "text": "Prof: A secure system must balance all three. A system that is so secure nobody can log in has high Confidentiality but zero Availability." },
	{ "text": "Prof: Class Dismissed, prepare for a quiz next week class." }
],
"DIET302_Day71": [
	{ "text": "Prof: Welcome back. Last time we discussed the CIA Triad. And I told you to prepare for our quiz today." },
	{ "text": "Prof: I'll give you time to review, make sure to familiarize yourself with the concepts given last week." },
	{ "text": "Prof: Prepare your ballpens, we'll start in a bit." }
],
"DIET203_Day59": [
	{"text":"Prof: Good afternoon, seniors."},
	{ "text": "Prof: Welcome to Gender and Society. I am glad you are all here." },
	{ "text": "Prof: Before we begin, a house rule: We will discuss sensitive topics like identity, inequality, and culture. We must remain respectful of different perspectives." },
	{ "text": "Prof: Many people think 'Gender' and 'Sex' are the same thing. In this course, we will learn that they are very different." },
	{ "text": "Prof: One is biological—what you are born with. The other is social—what society expects you to be." },
	{ "text": "Prof: Understanding this distinction is the key to understanding how our society functions." },
	{"text": "Prof: We'll divulge into these topics next week for our first discussion. Dismissed."}
],
"DIET203_Day66": [
	{ "text": "Prof: Good morning. Today, we define our core terms: **Sex** and **Gender**." },
	{ "text": "Prof: **Sex** refers to biological characteristics: chromosomes, hormones, and anatomy. It is classified as Male or Female." },
	{ "text": "Prof: **Gender** refers to the social and cultural roles, behaviors, and expectations associated with those biological categories. It is classified as Masculine or Feminine." },
	{ 
		"text": "Let's test this. If I say 'Women can give birth because they have a uterus', what am I describing?",
		"options": [
			{ 
				"label": "Gender.", 
				"response_text": "Prof: Incorrect. Having a uterus is a biological, anatomical fact. That falls under 'Sex'." 
			},
			{ 
				"label": "Sex.", 
				"response_text": "Prof: Correct. That is a biological function. Now, if I said 'Women should do the housework', that would be a Gender role." 
			}
		]
	},
	{ "text": "Prof: Remember: Sex is nature. Gender is culture. Sex is what you are; Gender is what you do." },
	{"text": "Prof: Hope you learned something today. See you next week class."}
],
"DIET203_Day73": [
	{"text" : "Prof: Good morning class, and this will be our last meeting for the semester."},
	{ "text": "Prof: Last time, we agreed that Gender is a social construct. But how do we learn it?" },
	{ "text": "Prof: We call this process Gender Socialization. It is how society teaches us how to behave 'correctly' as a boy or a girl." },
	{ "text": "Prof: Consider a toy store. One aisle is pink with dolls, the other is blue with trucks." },
	{ 
		"text": "Prof: Does a baby naturally prefer these colors, or are they taught to prefer them?",
		"options": [
			{ 
				"label": "They naturally prefer them.", 
				"response_text": "Prof: Research suggests otherwise. Studies show that without adult influence, toddlers do not have strong color preferences based on gender." 
			},
			{ 
				"label": "They are taught.", 
				"response_text": "Prof: Exactly. This is socialization. The marketing, the parents, and the media tell the child which toys are 'appropriate' for them." 
			}
		]
	},
	{ "text": "Prof: The family, the school, and the media are 'Agents of Socialization'. They reinforce these rules every day." },
	{ "text": "Prof: Thank you class for your time, goodluck on your journey class. Dismissed." }
],
	# --- FALLBACK (If the specific day is missing) --
	"DEFAULT": [
		{"text": "The room is quiet. No class is currently in session."},
		{"text": "I guess today's class is vacant."}
	]
}

func _ready():
	spawn_professor()
	# 1. Decide WHICH dialogue to play based on Global conditions
	load_correct_dialogue()

	# 2. INSTANTLY snap camera to the start position
	camera.position = cam_start.position
	
	# 3. Begin the scene
	start_lecture()

func load_correct_dialogue():
	# Construct the unique key based on Global variables
	# Example Result: "ITC201_Day1"
	# Make sure your Global.gd has these variables!
	var room_name = GameManager.current_lecture_room if "current_lecture_room" in GameManager else "ITC201"
	var day_num = GameManager.current_day if "current_day" in GameManager else 1
	
	var dynamic_key = room_name + "_Day" + str(day_num)
	print("LectureScene: Attempting to load key: ", dynamic_key)
	
	# Check the library
	if dialogue_library.has(dynamic_key):
		dialogue_data = dialogue_library[dynamic_key]
	else:
		print("LectureScene: Key not found. Loading DEFAULT.")
		dialogue_data = dialogue_library["DEFAULT"]

func start_lecture():
	# Emit signal so mobile UI knows to hide
	lecture_started.emit() 
	
	start_camera_pan()
	is_dialogue_active = true
	dialogue_box.visible = true
	show_current_line()

func start_camera_pan():
	var tween = create_tween()
	# Move from CURRENT position (Start) to the END marker position
	tween.tween_property(camera, "position", cam_end.position, pan_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func show_current_line():
	if current_line_index < dialogue_data.size():
		var line_data = dialogue_data[current_line_index]
		
		text_label.text = line_data["text"]
		text_label.visible_characters = 0
		is_typing = true
		
		if type_tween: type_tween.kill()
		type_tween = create_tween()
		
		var time = text_label.text.length() * dialogue_speed
		
		type_tween.tween_property(text_label, "visible_characters", text_label.text.length(), time)
		
		# Connect finished signal to our logic checker
		type_tween.finished.connect(on_typing_finished.bind(line_data))
		
	else:
		end_dialogue()

func on_typing_finished(line_data):
	# 1. Ensure typing status is off
	is_typing = false
	
	# 2. Check for options
	if line_data.has("options"):
		# Show the buttons AND lock the player input
		show_options(line_data["options"])
	else:
		# Do nothing. The player is free to press Space to go to the next line.
		pass

func show_options(options):
	is_waiting_for_choice = true
	
	for opt in options:
		var btn = Button.new()
		btn.text = opt["label"]
		btn.focus_mode = Control.FOCUS_NONE
		
		# FIXED: Pass the WHOLE dictionary using .bind()
		# This sends {label: "Yes", response_text: "..."} to the next function
		btn.pressed.connect(on_option_clicked.bind(opt))
		
		option_list.add_child(btn)

func on_option_clicked(opt_data):
	# 1. Clear buttons
	for child in option_list.get_children():
		child.queue_free()
	
	is_waiting_for_choice = false
	
	# 2. HANDLE DATA (Check for both types)
	
	# Case A: It has a simple one-line response
	if opt_data.has("response_text"):
		var new_line = { "text": opt_data["response_text"] }
		dialogue_data.insert(current_line_index + 1, new_line)

	# Case B: It has a multi-line follow up (Array)
	elif opt_data.has("follow_up"):
		var lines = opt_data["follow_up"]
		# Loop backwards to insert them in the correct order
		for i in range(lines.size() - 1, -1, -1):
			var new_line = { "text": lines[i] }
			dialogue_data.insert(current_line_index + 1, new_line)

	# 3. Advance dialogue
	current_line_index += 1
	show_current_line()

func _input(event):
	# Only listen if dialogue is active and the key is pressed
	if is_dialogue_active and event.is_action_pressed("ui_accept"):
		
		# HARD BLOCK: If options are visible, IGNORE this key press.
		if is_waiting_for_choice:
			return

		# Logic for skipping text vs next line
		if is_typing:
			rush_text()
		else:
			current_line_index += 1
			show_current_line()

func rush_text():
	# 1. Kill the typing animation
	if type_tween:
		type_tween.kill() 
		type_tween = null
	
	# 2. Show all text immediately
	text_label.visible_characters = -1
	is_typing = false
	
	# 3. Manually trigger the finish logic
	var current_line = dialogue_data[current_line_index]
	on_typing_finished(current_line)

func end_dialogue():
	# Emit signal so mobile UI can reappear before transition (if needed)
	lecture_finished.emit() 
		
	is_dialogue_active = false
	dialogue_box.visible = false
	
	# 1. Get the current room ID (e.g., "ITC402")
	var current_room_id = "DEFAULT"
	if "current_lecture_room" in GameManager:
		current_room_id = GameManager.current_lecture_room
	
	print("Lecture Ended. Transitioning to room ID: ", current_room_id)

	# 2. Find the matching file path in our Dictionary
	var target_path = ""
	
	if room_scene_map.has(current_room_id):
		target_path = room_scene_map[current_room_id]
	else:
		print("ERROR: Room ID '" + current_room_id + "' not found in room_scene_map. Using Default.")
		target_path = room_scene_map["DEFAULT"]

	# 3. Trigger the Scene Changer
	# Optional: You can add a spawn point name if your rooms have specific spawn markers for entering from a lecture
	SceneChanger.change_scene_to_file(target_path, "Lecture_SpawnPoint")

func spawn_professor():
	# 1. Determine which room we are in
	var current_room = "DEFAULT"
	if "current_lecture_room" in GameManager:
		current_room = GameManager.current_lecture_room
	
	# 2. Get the file path
	var scene_path = prof_scene_map["DEFAULT"]
	if prof_scene_map.has(current_room):
		scene_path = prof_scene_map[current_room]
	else:
		print("No professor scene found for " + current_room + ". Loading Default.")
	
	# 3. Load and Instance the Scene
	# Check if file exists first to avoid crashes
	if ResourceLoader.exists(scene_path):
		var prof_scene = load(scene_path)
		var prof_instance = prof_scene.instantiate()
		
		# 4. Clean up any previous professor (Safety check)
		for child in prof_spawn_point.get_children():
			child.queue_free()
		
		# 5. Add the new professor to the scene
		prof_spawn_point.add_child(prof_instance)
		
		# Optional: If your tscn root is not centered, reset position
		prof_instance.position = Vector2.ZERO
	else:
		push_error("Professor scene not found at path: " + scene_path)
