class_name Data
## Alle Texte und Inhalte. Zeilenpräfix: "@" = Spieler, "*" = Erzählung, sonst Besucher.
## Keine Gedankenstriche in Spieltexten.

const TIDEWATCH_URL := "https://jimgarrett.itch.io/tidewatch"

const NIGHTS := {
	1: {"title": "Night 1: Tuesday", "times": ["23:40", "02:10"], "intro": [
		"*The last train has gone. The station breathes slowly, like something asleep.",
		"*You work the night shift at the Lost Property Office. Behind you, twenty things wait on the shelf for someone to remember them.",
		"*One of them has no tag at all. A small wooden music box. It has been here longer than you."]},
	2: {"title": "Night 2: Wednesday", "times": ["22:50", "01:30", "04:00"], "intro": [
		"*Rain on the glass roof. The lamp over the counter hums.",
		"*Someone has wound the music box again. You are almost sure it was not you."]},
	3: {"title": "Night 3: Thursday", "times": ["23:15", "02:20", "04:40"], "intro": [
		"*Snow is coming. You can smell it on the platform.",
		"*Tonight is your last shift before the office is moved to the new hall."]},
}

## Fundstücke. back = Text der Rückseite (String oder Dict nach Nacht).
const ITEMS := [
	{"id": "timer", "name": "Kitchen timer", "tag": "Found on a bench, Platform 2. Ticks loudly.", "back": "A bell inside. The dial runs from 0 to 60."},
	{"id": "pocketwatch", "name": "Pocket watch", "tag": "Found in a coat, Platform 1. Gold colored.", "back": "Twelve numbers. A tiny crack in the glass. No bell."},
	{"id": "scarf_blue", "name": "Blue scarf", "tag": "Found on the last train from the east. Wool, blue with white stripes.", "back": "One end is shorter than the other. Stitched in white at the short end: Edith."},
	{"id": "scarf_red", "name": "Red scarf", "tag": "Found in the waiting hall. Wool, red with gold stripes.", "back": "Both ends are even. Stitched at one end: Rosa."},
	{"id": "teddy", "name": "Teddy bear", "tag": "Found under a seat, Platform 3. Brown.", "back": "One eye is a button, the other is stitched. A bald patch on the left paw."},
	{"id": "rabbit", "name": "Toy rabbit", "tag": "Found under a seat, Platform 3. Grey, long ears.", "back": "Two button eyes. A tiny tag says: Hoppel."},
	{"id": "thermos", "name": "Green thermos", "tag": "Found in the old Eastern train, conductor's compartment. Dented.", "back": "The cup on the lid has a chip on the left side. Still a little warm."},
	{"id": "lunchbox", "name": "Green lunchbox", "tag": "Found on the ticket hall floor. Green metal.", "back": "A half eaten sandwich. You decide not to look closer."},
	{"id": "lantern", "name": "Signal lantern", "tag": "Found by the sheds. Does not shine.", "back": "A railway number is scratched into the bottom: 114."},
	{"id": "harmonica", "name": "Harmonica", "tag": "Found at the east gate. Silver.", "back": "A tiny moon is drawn on the back, in marker. It looks a little like a banana."},
	{"id": "violin", "name": "Violin", "tag": "Found on the platform bench. No case.", "back": "One string is missing. Inside, a label from a shop that closed years ago."},
	{"id": "hat", "name": "Grey felt hat", "tag": "Found on a hook in the waiting hall. Feather in the band.", "back": "A short pheasant feather in the band. Inside the rim, in pencil: B. R."},
	{"id": "cap", "name": "Flat cap", "tag": "Found on Platform 4. Green wool.", "back": "A name tag inside says: Hanno. Moth holes near the peak."},
	{"id": "umbrella", "name": "Red umbrella", "tag": "Found at the station door. Three ribs bent.", "back": "Wet. It is always wet, no matter how long it stays here."},
	{"id": "glasses", "name": "Round glasses", "tag": "Found in the ticket hall.", "back": "Thin wire frames. The left lens is clearer than the right."},
	{"id": "key", "name": "Brass key", "tag": "Found on the stairs. Too big for a door.", "back": "It has a tiny number: 7. You never found the lock."},
	{"id": "glove", "name": "Leather glove", "tag": "Found on the east platform. Only the left one. Very old.", "back": "Embroidered inside the cuff, in red thread: E. W."},
	{"id": "book", "name": "Travel journal", "tag": "Found on the train from the coast. Blue cover.", "back": "Every page is a drawing of a different platform. The last page is empty."},
	{"id": "camera", "name": "Old camera", "tag": "Found in a waiting room. No film.", "back": "The shutter works. Somebody scratched a tiny heart next to the lens."},
	{"id": "musicbox", "name": "Music box", "tag": "No tag. Nobody remembers who brought it.", "back": ""},
]

static func musicbox_back(night: int) -> String:
	match night:
		1: return "Nothing on the bottom but dust. The key is stiff, as if no one has used it in years."
		2: return "Under the felt lining, scratched with a pin: E. W."
		_: return "Under the felt: E. W. and a date, December 1962. The tune is a waltz, slow and a little sad."

const VISITOR_NAMES := {"mara": "Mara", "teodor": "Teodor", "ines": "Ines", "kuno": "Kuno", "pia": "Pia", "bram": "Bram"}

## Begegnungen. right/near sind Item-IDs. Rückkehrer haben "back_after" und "choices" statt Items.
const ENCOUNTERS := [
	{"id": "mara1", "night": 1, "who": "mara", "right": "timer", "decoy": "pocketwatch",
	 "intro": ["Hello? Is this the lost things office?", "@Night shift, yes. What did you lose?", "Something round. It ticks, but it isn't a clock.", "I think I left it on a bench. I was in such a hurry."],
	 "asks": [
		{"q": "Does it have numbers on it?", "a": ["Yes, up to sixty. Not twelve. I always thought that was funny."]},
		{"q": "What do you use it for?", "a": ["For waiting. My gran set it when something was in the oven.", "It rings when the time is up."]},
		{"q": "Do you know that music box on the shelf?", "clue": true, "a": ["*She tilts her head. Then, without noticing, she hums a few notes.", "Sorry. I know that tune from somewhere. Gran hummed it while she cooked.", "But probably every gran has a tune like that."]}],
	 "good": ["*She holds it to her ear and smiles.", "Still ticking. Thank you! Gran would have haunted me if I lost it.", "*The doorbell rings behind her."],
	 "near": ["It's lovely. But it has twelve numbers, and it doesn't ring.", "*She hands it back politely and looks at her shoes.", "Never mind. Thank you for trying.", "*She leaves without what she came for."],
	 "wrong": ["Oh. No, I'm sorry, that isn't it.", "*She waits a moment, then shrugs and walks out to the platform empty handed."]},

	{"id": "teodor1", "night": 1, "who": "teodor", "right": "scarf_blue", "decoy": "scarf_red",
	 "intro": ["Good evening. I am looking for a scarf.", "Blue, with white stripes. My wife knitted it.", "*He rubs his neck. The station is cold tonight."],
	 "asks": [
		{"q": "Where did you lose it?", "a": ["On the last train from the east. It was warm inside, so I took it off.", "Foolish, at my age."]},
		{"q": "Anything else that would help?", "a": ["One end is shorter than the other. She ran out of wool.", "And she stitched her name on the short end. In white."]},
		{"q": "Do you know that music box on the shelf?", "clue": true, "a": ["*He leans closer to the shelf and says nothing for a while.", "A waltz, slow. I heard it years ago in a waiting hall, in the snow.", "I never found out who played it. Edith was with me. She loved it."]}],
	 "good": ["*He wraps it around his neck and lets the short end hang.", "Edith said it would keep me out of trouble. It never did.", "*He tips an invisible hat and leaves."],
	 "near": ["Red. No, no. Edith never knitted red. She said it made me look like a signal.", "*He thanks you anyway and steps out into the cold."],
	 "wrong": ["No, I'm sorry. That is not mine.", "*He goes slowly, one hand at his bare neck."]},

	{"id": "ines1", "night": 2, "who": "ines", "right": "teddy", "decoy": "rabbit",
	 "intro": ["*Only a pair of eyes looks over the counter. A yellow raincoat, a lot too big.", "I lost my bear. He isn't a baby bear. He's a bear who works.", "Dad is buying tickets. So I only have two minutes."],
	 "asks": [
		{"q": "What does he look like?", "a": ["Brown. One eye is a button and the other one is stitched.", "He lost some fur on his left paw. From holding on."]},
		{"q": "What is his job?", "a": ["He guards my suitcase. But he fell asleep on the job."]},
		{"q": "Do you know that music box on the shelf?", "clue": true, "a": ["*She looks at the box for a long time.", "It plays at night when nobody winds it. I heard it last winter, when we waited here.", "Please don't tell Dad. He thinks I made it up."]}],
	 "good": ["*She hugs the bear so tightly it squeaks.", "Thank you, Night Person!", "*She runs off, a yellow spot in the dark."],
	 "near": ["He has long ears. He's not a bunny. He's a bear.", "*She looks at the rabbit, then at you, deeply disappointed. Then she wanders off."],
	 "wrong": ["That's a stranger.", "*She goes away with her lip trembling. Her dad's voice calls from the hall."]},

	{"id": "kuno1", "night": 2, "who": "kuno", "right": "thermos", "decoy": "lunchbox",
	 "intro": ["Evening. Kuno, signal box. I lost my thermos on the 22:10.", "Green. Dented. Keeps tea hot for fourteen hours. Don't laugh, it has done longer."],
	 "asks": [
		{"q": "Anything special about it?", "a": ["The cup on the lid has a chip. Left side. A signal fitter bit it in 2009.", "I haven't forgiven him."]},
		{"q": "Where exactly did you leave it?", "a": ["In the conductor's compartment of the old Eastern train. The one that doesn't run any more.", "They still park it behind the sheds."]},
		{"q": "Do you know that music box on the shelf?", "clue": true, "a": ["*Kuno's face changes.", "That came in on the Eastern train. The night they closed the line. I carried it in myself.", "It was lying on the conductor's seat, already wound. The tune was playing.", "I'd say don't wind it. But everyone does."]}],
	 "good": ["*He unscrews the cup and sniffs.", "Still warm! Well. Warmish.", "*He drinks straight from the thermos and nods at you."],
	 "near": ["Green, yes. But that's a lunchbox.", "*He laughs, a short bark. Close, he says. Not close enough."],
	 "wrong": ["Not mine. Never mind. I'll live on bad coffee.", "*He pulls his vest tighter and goes back to the signal box."]},

	{"id": "mara2", "night": 2, "who": "mara", "back_after": "mara1",
	 "intro_good": ["Hi. It's me again.", "I wound the timer at home and it rang right on time. For a second the flat smelled like Gran's kitchen.", "*She puts her hands in her coat pockets and does not leave."],
	 "intro_other": ["Hello again. I found nothing. I thought maybe your night is luckier than mine.", "*She doesn't ask for anything. She just wants to talk."],
	 "choices": [
		{"q": "Tell me about your grandmother.", "a": ["Her name was Elena. Elena Wolf. She fed the whole street.", "She came on this line every Sunday, to see her sister. With a bag of cakes and her good gloves."]},
		{"q": "Shall I play the music box for you?", "clue": true, "a": ["*You wind the little key. The waltz begins, slow.", "That's it. That's exactly the song.", "But Gran hated music boxes. She said they sound like a clock that forgot how to count."]}],
	 "bye": ["Thanks for listening. Good night.", "*The door closes softly."]},

	{"id": "pia1", "night": 3, "who": "pia", "right": "harmonica", "decoy": "violin",
	 "intro": ["Hey. I busk by the east gate. I lost my harmonica.", "It's small and silver. There's a sticker on the back, a tiny moon."],
	 "asks": [
		{"q": "What do you play?", "a": ["Old tunes. Station tunes. The things people hum when they wait."]},
		{"q": "Who drew the moon?", "a": ["My mum. It looks like a banana, honestly. Everyone says so."]},
		{"q": "Do you know that music box on the shelf?", "clue": true, "a": ["*She leans in and hums three notes. Then she goes quiet.", "That's the Winter Waltz. Nobody has the sheet music. I've looked for years.", "Someone called E. Wenzel wrote it, I think. Or that's just what people say."]}],
	 "good": ["*She blows one soft note. It sounds a lot like the first note of the waltz.", "Found again! Same key and everything.", "*She grins and nods toward the gate."],
	 "near": ["That's a violin. I can't even carry a tune on one.", "*She laughs and shakes her head. No harmonica tonight, then."],
	 "wrong": ["Not mine, sorry.", "*She pulls her beanie down. There will be no music at the east gate tonight."]},

	{"id": "bram1", "night": 3, "who": "bram", "right": "hat", "decoy": "cap",
	 "intro": ["Don't mind me. I only need my hat.", "Grey felt. A short feather in the band. It has been with me since the Eastern line was still running."],
	 "asks": [
		{"q": "You worked on the Eastern line?", "a": ["Porter. Thirty years. Carried more bags than I can count."]},
		{"q": "Why the feather?", "a": ["The last passenger gave it to me. A woman, winter of '62.", "She said keep it for luck. Then she was gone into the snow."]},
		{"q": "Do you know that music box on the shelf?", "clue": true, "a": ["*He does not look at the box. He looks at the floor.", "Don't give it to anyone who asks too nicely.", "There was a woman once who had one in her lap, wrapped in her coat. She left it on the seat.", "I never told anyone. Her initials were on the box. And on her gloves."]}],
	 "good": ["*He sets it on his head and straightens his back.", "There. Now I'm a porter again.", "*He touches the brim at you and walks out."],
	 "near": ["A cap. I haven't worn a cap since I was a boy.", "*He puts it back on the counter very gently, as if it might be someone's."],
	 "wrong": ["No. No, that isn't it.", "*He nods slowly, a bald man in a cold hall, and goes."]},

	{"id": "teodor2", "night": 3, "who": "teodor", "back_after": "teodor1",
	 "intro_good": ["Good morning. Almost morning.", "*He has the scarf on, short end hanging.", "I wanted to say it is warmer with it. In more ways than one."],
	 "intro_other": ["Good morning. Almost morning.", "*He has no scarf. His collar is turned up.", "I came to thank you anyway. Few people ask what a lost thing is worth."],
	 "choices": [
		{"q": "Tell me about Edith.", "a": ["She hummed when she was nervous. Hummed everything. Never the right notes.", "She passed last winter. I keep coming to this station in case she is on the next train."]},
		{"q": "Shall I play the music box for you?", "clue": true, "a": ["*You wind the key. The waltz drifts through the empty hall.", "*He closes his eyes.", "I am an old fool who hears her in everything. But thank you."]}],
	 "bye": ["Good night, then. Or good morning.", "*The doors hiss. He is gone."]},
]

const FINALE := [
	"*Dawn. The first train of the morning slides into the station, empty.",
	"*The office is quiet. On the shelf, the music box sits where it always sat. No tag. Nobody came for it.",
	"*Then the little key turns, by itself, one click at a time. The waltz plays once, slowly, to the end.",
	"*You close the shelf. Whoever it belonged to, it will still be here tomorrow.",
]
