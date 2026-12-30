extends Node
# Shared things: materials, items, recipes, spells, sounds.

const ITEMS := { # name, what it does when held
	# stations, steel and photography, 2026-12-27. SUGGESTED names, JC has not looked at them yet
	"woodbench": ["Woodbench", ""], "stonecutter": ["Stonecutter", ""], "hobbytable": ["Hobby Table", ""], "camerabench": ["Camera Bench", ""], "forge": ["Forge", ""], "ironstone": ["Ironstone", ""], "charcoal": ["Charcoal", ""], "steel": ["Steel", ""],
	"steelsword": ["Steel Sword", "tool"], "embersword": ["Ember Sword", "tool"], "frostsword": ["Frost Sword", "tool"], "stormsword": ["Storm Sword", "tool"], "tyranthorn": ["Tyrant's Horn", "tool"], "steelhammer": ["Steel Hammer", "tool"], "steelrake": ["Steel Rake", "tool"], "woodspan": ["Rope Bridge", "tool"], "steelspan": ["Steel Bridge", "tool"],
	"swordrack": ["Sword Rack", "place"], "steellamp": ["Steel Lamp Post", "place"], "steelgate": ["Steel Fence", "place"], "steelchair": ["Steel Chair", "place"],
	"bow": ["Bow", "tool"], "fairybow": ["Fairy Bow", "tool"], "arrow": ["Arrow", ""], "emberarrow": ["Ember Arrow", ""], "frostarrow": ["Frost Arrow", ""], "stormarrow": ["Storm Arrow", ""], "spear": ["Spear", "tool"], "homespear": ["Homing Spear", "tool"], "sharkspear": ["Shark Spear", "tool"], "glider": ["Glider", "tool"], "greedhammer": ["Greedy Hammer", "tool"], "vinerake": ["Vine Rake", "tool"],
	"bookshelf": ["Bookshelf", "place"], "birdhouse": ["Birdhouse", "place"], "wardrobe": ["Wardrobe", "place"], "grandbed": ["Curtain Bed", "place"], "longtable": ["Long Table", "place"], "throne": ["Throne", "place"],
	"camera": ["Camera", "tool"], "frame": ["Picture Frame", "tool"], "film": ["Film", ""], "moonfilm": ["Moon Film", ""], "fairyfilm": ["Fairy Film", ""], "lensglass": ["Lens Glass", ""], "farglass": ["Far Glass", ""], "softshutter": ["Soft Shutter", ""],
	"plainlens": ["Plain Lens", ""], "tapelens": ["Tape Lens", ""], "flashlens": ["Flash Lens", ""], "reellens": ["Home Reel Lens", ""], "fliplens": ["Flip Lens", ""], "greenlens": ["Four Greens Lens", ""], "instantlens": ["Instant Lens", ""], "tinlens": ["Silver Lens", ""], "pinklens": ["Pinkleaf Lens", ""], "nightlens": ["Night Lens", ""], "dreamlens": ["Double Dream Lens", ""],
	"coffeebean": ["Coffee Beans", "eat"], "cocoabean": ["Cocoa Beans", "eat"], "blackbean": ["Black Beans", "eat"], "redbean": ["Red Beans", "eat"], "greenbean": ["Green Beans", "eat"],
	"sand": ["Sand", ""], "jar": ["Glass Jar", ""], "trunk": ["Trunk", "place"], "jarshelf": ["Jar Shelf", "place"], "wood": ["Wood", ""], "stone": ["Stone", ""], "fiber": ["Reed Fiber", ""], "berry": ["Berries", "eat"], "mushroom": ["Mushroom", "eat"],
	"glowcap": ["Glowcap", ""], "clay": ["Clay", ""], "moonbell": ["Moonbell", ""], "bone": ["Old Bone", ""], "ash": ["Demon Ash", ""],
	"torch": ["Torch", "place"], "brick": ["Brick", ""], "glowstone": ["Glowstone", "place"], "stew": ["Forest Stew", "eat"],
	"cordial": ["Moon Cordial", "eat"], "syrup": ["Lantern Syrup", "eat"], "rope": ["Rope", ""], "chair": ["Rocking Chair", "place"],
	"table": ["Little Table", "place"], "pot": ["Clay Pot", "place"], "potted": ["Potted Moonbell", "place"], "ward": ["Ward Lantern", "place"],
	"chime": ["Bone Chime", "place"], "rug": ["Woven Rug", "place"], "redpaint": ["Red Paint", "paint"], "bluepaint": ["Blue Paint", "paint"], "toasted": ["Toasted Mushroom", "eat"],
	"blueapple": ["Blueapple", "eat"], "shadowberry": ["Shadowberries", "eat"],
	"jam": ["Berry Jam", "eat"], "broth": ["Mushroom Broth", "eat"], "skewer": ["Campfire Skewer", "eat"], "moonstew": ["Moon Stew", "eat"], "nightstew": ["Night Stew", "eat"], "punch": ["Starlight Punch", "eat"],
	"pie": ["Blueapple Pie", "eat"], "cider": ["Blueapple Cider", "eat"], "shade": ["Shade Syrup", "eat"],
	"glowjar": ["Glow Jar", "place"], "firebowl": ["Fire Bowl", "place"], "barrel": ["Barrel", "place"], "bench": ["Log Bench", "place"], "stoneseat": ["Stone Seat", "place"], "statue": ["Standing Stone", "place"], "bed": ["Reed Bed", "place"], "bluerug": ["Blue Rug", "place"],
	"moonlamp": ["Moon Lamp", "place"], "redtorch": ["Red Torch", "place"], "bluetorch": ["Blue Torch", "place"], "perch": ["Perch", "place"],
	"greenpaint": ["Green Paint", "paint"], "blackpaint": ["Black Paint", "paint"], "whitepaint": ["White Paint", "paint"],
	"feather": ["Blue Feather", "part"], "shell": ["Shell", "part"], "antler": ["Antler", "part"], "crystal": ["Crystal", "part"], "bell": ["Old Bell", "part"], "oldkey": ["Old Key", "part"], "skull": ["Bird Skull", "part"], "ribbon": ["Red Ribbon", "part"], "ring": ["Lost Ring", "part"], "thorn": ["Great Thorn", "part"], "eyeball": ["Odd Eye", "part"], "star": ["Fallen Star", "part"],
	# from beasts. SUGGESTED names and words
	"fairydust": ["Fairy Dust", ""], "crabclaw": ["Crab Claw", ""], "livingbark": ["Living Bark", ""], "blackmane": ["Black Mane", ""], "trolltooth": ["Troll Tooth", ""], "purplegoo": ["Purple Goo", ""], "beanquill": ["Bean Quill", ""], "yetifur": ["Yeti Fur", ""], "lure": ["Angler Light", ""], "fish": ["Raw Fish", "eat"],
	"sunscale": ["Sun Scale", ""], "nectar": ["Wiztrap Nectar", ""], "stormscale": ["Storm Scale", ""], "sharktooth": ["Shark Tooth", ""], "ink": ["Squid Ink", ""], "brightscale": ["Bright Scale", ""], "blobjelly": ["Blob Jelly", ""],
	"grilledfish": ["Grilled Fish", "eat"], "crabsoup": ["Crab Soup", "eat"], "fishstew": ["Fish Stew", "eat"], "sweetnectar": ["Sweet Nectar", "eat"], "blobjam": ["Wobbly Jam", "eat"], "fairytea": ["Fairy Tea", "eat"], "gillcandy": ["Gill Candy", "eat"], "hotbeans": ["Hot Beans", "eat"], "barktea": ["Bark Tea", "eat"],
	"purplepaint": ["Purple Paint", "paint"], "furrug": ["Yeti Rug", "place"], "manerug": ["Black Mane Rug", "place"], "anglerlamp": ["Angler Lamp", "place"], "sunjar": ["Sun Jar", "place"], "stormlamp": ["Storm Lamp", "place"],
	# things to brew, 2026-12-27. SUGGESTED names and words, JC has not looked at them yet
	"coffee": ["Hot Coffee", "eat"], "cocoa": ["Hot Cocoa", "eat"], "beansoup": ["Bean Soup", "eat"], "chili": ["Red Chili", "eat"], "greenpie": ["Green Pie", "eat"], "chocolate": ["Chocolate", "eat"], "dipped": ["Dipped Berries", "eat"], "mocha": ["Midnight Mocha", "eat"], "reedroll": ["Reed Roll", "eat"], "fishpie": ["Fish Pie", "eat"],
	"crabbake": ["Crab Bake", "eat"], "pudding": ["Trembling Pudding", "eat"], "noodles": ["Black Noodles", "eat"], "tart": ["Shadow Tart", "eat"], "cake": ["Wizard Cake", "eat"], "trailmix": ["Trail Mix", "eat"], "sunbroth": ["Sun Broth", "eat"], "nectartea": ["Nectar Tea", "eat"], "pickles": ["Pickled Beans", "eat"], "smokedfish": ["Smoked Fish", "eat"],
	"candyapple": ["Candy Blueapple", "eat"], "stuffed": ["Stuffed Mushroom", "eat"], "beansalad": ["Bean Salad", "eat"], "refried": ["Refried Beans", "eat"], "everything": ["Everything Stew", "eat"], "mooncider": ["Moon Cider", "eat"], "glowsoup": ["Glow Soup", "eat"], "sleepsoup": ["Sleepy Soup", "eat"], "beanjam": ["Bean Jam", "eat"], "platter": ["Shore Platter", "eat"], "goostew": ["Purple Stew", "eat"],
	"barktonic": ["Barkskin Tonic", "eat"], "fairycordial": ["Fairy Cordial", "eat"], "sharktonic": ["Shark Tonic", "eat"], "quicktonic": ["Quick Tonic", "eat"], "firefly": ["Firefly Drink", "eat"], "trollbrew": ["Troll Brew", "eat"],
	"firejar": ["Fire Jar", "throw"], "goojar": ["Goo Jar", "throw"], "stormjar": ["Storm Jar", "throw"], "smokejar": ["Smoke Jar", "throw"], "sleepjar": ["Sleep Jar", "throw"], "growjar": ["Growing Jar", "throw"], "inkjar": ["Ink Jar", "throw"], "bouncejar": ["Bounce Jar", "throw"], "quillball": ["Quill Ball", "throw"],
	"lantern": ["Glowcap Lantern", "place"], "candle": ["Nectar Candle", "place"], "fursofa": ["Fur Sofa", "place"], "moonbasin": ["Moon Basin", "place"], "toadstool": ["Toadstool Seat", "place"], "quillpost": ["Quill Post", "place"], "sharkjaw": ["Shark Jaw", "place"], "fishrack": ["Fish Rack", "place"], "fishbowl": ["Fish Bowl", "place"],
	"brightjar": ["Bright Jar", "place"], "fairyjar": ["Fairy Lights", "place"], "desk": ["Writing Desk", "place"], "campfire": ["Campfire", "place"], "hourglass": ["Hourglass", "place"], "littletree": ["Little Tree", "place"], "beanpot": ["Potted Bean", "place"], "crate": ["Crate", "place"], "potiontable": ["Potion Table", "place"], "banner": ["Red Banner", "place"], "bluebanner": ["Blue Banner", "place"],
	"furbed": ["Fur Bed", "place"], "boneseat": ["Bone Seat", "place"], "sunthrone": ["Sun Throne", "place"], "scarebeast": ["Scarebeast", "place"], "toothpost": ["Tooth Post", "place"], "glowpost": ["Glow Post", "place"], "stonelamp": ["Stone Lamp", "place"], "bonelamp": ["Bone Lamp", "place"], "plot": ["Garden Bed", "place"],
	"yellowpaint": ["Yellow Paint", "paint"], "pinkpaint": ["Pink Paint", "paint"], "tealpaint": ["Teal Paint", "paint"], "brownpaint": ["Brown Paint", "paint"], "greypaint": ["Grey Paint", "paint"], "orangepaint": ["Orange Paint", "paint"], "fairypaint": ["Fairy Paint", "paint"], "goblinscale": ["Goblin Scale", ""],
	"redflower": ["Red Flower", ""], "blueflower": ["Blue Flower", ""], "yellowflower": ["Yellow Flower", ""], "whiteflower": ["White Flower", ""], "reddye": ["Red Dye", "dye"], "bluedye": ["Blue Dye", "dye"], "yellowdye": ["Yellow Dye", "dye"], "whitedye": ["Washing Water", "dye"], "greendye": ["Green Dye", "dye"], "purpledye": ["Purple Dye", "dye"], "orangedye": ["Orange Dye", "dye"], "blackdye": ["Black Dye", "dye"], "rod": ["Fishing Rod", "tool"], "brightrod": ["Bright Rod", "tool"], "rake": ["Rake", "tool"], "rainrake": ["Rain Rake", "tool"], "fairyrake": ["Fairy Rake", "tool"], "hammer": ["Hammer", "tool"], "stormhammer": ["Storm Hammer", "tool"], "quakehammer": ["Quake Hammer", "tool"], "wrench": ["Wrench", "tool"], "moonwrench": ["Moon Wrench", "tool"], "sketchbook": ["Sketchbook", "tool"], "blankrune": ["Smooth Stone", "carve"], "telescope": ["Telescope", "place"], "clearlens": ["Clear Lens", ""], "moonlens": ["Moon Lens", ""], "starlens": ["Star Lens", ""], "goblincandle": ["Goblin Candle", "place"], "growcandle": ["Garden Candle", "place"], "starcandle": ["Star Candle", "place"], "musicbox": ["Music Box", "place"], "snowglobe": ["Snow Globe", "place"], "chinacat": ["China Cat", "place"], "shipbell": ["Ship Bell", "place"], "oldclock": ["Stopped Clock", "place"], "woodduck": ["Wooden Duck", "place"], "teapot": ["Blue Teapot", "place"], "oldboot": ["Old Boot", "place"], "marblehead": ["Marble Head", "place"], "shipbottle": ["Ship in a Bottle", "place"],
	# the living world. SUGGESTED
	"cactusfruit": ["Cactus Fruit", "eat"], "cactuswater": ["Cactus Water", "eat"], "cactusjam": ["Cactus Jam", "eat"], "gold": ["Gold Coin", ""], "goldpot": ["Pot of Gold", "place"], "easel": ["Easel", "place"], "goldpaint": ["Gold Paint", "paint"],
	# from the Mullet Eagle. SUGGESTED
	"proudfeather": ["Proud Feather", ""], "mullet": ["Lock of Mullet", ""], "eaglestatue": ["Eagle Statue", "place"], "skytonic": ["Sky Tonic", "eat"],
	"lilivine": ["Lili Vine", ""], "sporesac": ["Spore Sac", ""], "cleangel": ["Clean Gel", ""], "sporejar": ["Spore Jar", "throw"], "soapjar": ["Slippery Jar", "throw"], "lilytable": ["Lily Table", "place"],
	# making a place your own (yard.gd). SUGGESTED
	"fence": ["Wooden Fence", "place"], "stonefence": ["Stone Fence", "place"], "fencegate": ["Fence Gate", "place"], "pathstone": ["Path Stones", "place"], "hanglamp": ["Hanging Lantern", "place"], "lightstring": ["String of Lights", "place"], "ivycutting": ["Ivy Cutting", "tool"],
	"leafpaper": ["Leaf Wallpaper", "paint"], "starpaper": ["Star Wallpaper", "paint"], "stripepaper": ["Striped Wallpaper", "paint"], "checkfloor": ["Checkered Floor", "paint"], "swirlfloor": ["Swirl Floor", "paint"], "herringfloor": ["Woven Wood Floor", "paint"],
	"roseglass": ["Rose Glass", "paint"], "moonglass": ["Moon Glass", "paint"], "sunglass": ["Sun Glass", "paint"],
	# old places. SUGGESTED
	"mapscrap": ["Torn Map Piece", "tool"], "treasuremap": ["Treasure Map", "tool"],
	# finding your way, 2026-12-28. SUGGESTED
	"inkmap": ["Ink Map", "tool"], "broom": ["Flying Broom", "tool"], "stable": ["Stable", "place"],
	"beastjar": ["Beast Jar", "throw"]}
const FOOD := { # health, boost, seconds, words
	"skytonic": [20, "float", 300, "It tastes like a very long view. You weigh next to nothing"],
	"cactusfruit": [9, "", 0, "Sweet, once you get past the outside"], "cactuswater": [22, "hard", 60, "Cold. Your skin toughens up"], "cactusjam": [26, "swift", 90, "Bright pink. Health, and quicker feet"],
	"coffeebean": [4, "swift", 45, "Bitter. Your feet want to go"], "cocoabean": [8, "", 0, "Health, and a little happiness"], "blackbean": [7, "", 0, "A little health"], "redbean": [7, "", 0, "A little health"], "greenbean": [7, "", 0, "Crunchy. A little health"],
	"berry": [6, "", 0, "A little health"], "mushroom": [4, "", 0, "A little health"], "toasted": [18, "swift", 60, "Health, and quicker feet for a minute"],
	"stew": [40, "swift", 180, "Lots of health, and quicker feet"], "cordial": [10, "float", 90, "You feel nearly weightless"], "syrup": [10, "owl", 180, "The dark looks lighter"],
	"blueapple": [12, "", 0, "Cold and sweet. More health"], "shadowberry": [2, "shade", 30, "You feel hard to notice, for a moment"], "jam": [16, "", 0, "Health"], "broth": [14, "", 0, "Health, and a warm belly"],
	"skewer": [32, "", 0, "A lot of health"], "moonstew": [40, "float", 180, "Lots of health, and nearly weightless"], "nightstew": [40, "owl", 240, "Lots of health, and the dark looks lighter"], "punch": [100, "", 0, "You feel completely new"],
	"pie": [55, "", 0, "Half your health, in one slice"], "cider": [15, "swift", 240, "Quick feet for a good while"], "shade": [5, "shade", 150, "Nothing out here notices you"],
	"fish": [5, "", 0, "It would be better cooked"], "grilledfish": [28, "", 0, "Crisp outside. A good bit of health"], "crabsoup": [34, "", 0, "Salty and hot. A lot of health"], "fishstew": [45, "swift", 120, "Lots of health, and quicker feet"], "sweetnectar": [60, "", 0, "It tasted you first. More than half your health"], "blobjam": [18, "float", 150, "You feel nearly weightless, and a little sad"],
	"fairytea": [20, "float", 300, "Nearly weightless, for a good while"], "gillcandy": [6, "gills", 240, "You can breathe down there for a while"], "hotbeans": [22, "swift", 150, "Health, and feet on fire"], "barktea": [30, "", 0, "Tastes like standing still. Health"],
	"coffee": [12, "swift", 300, "Your feet are already leaving"], "cocoa": [35, "", 0, "Warm all the way down. Health"], "beansoup": [34, "", 0, "Thick and hot. Health"], "chili": [30, "", 0, "Hot in two ways. Health"], "greenpie": [42, "", 0, "Better than it sounds. Lots of health"], "chocolate": [22, "", 0, "Health, and a little happiness"], "dipped": [48, "", 0, "Gone before you noticed. Lots of health"],
	"mocha": [40, "swift", 480, "You may never sit down again"], "reedroll": [24, "", 0, "Chewy. Health"], "fishpie": [52, "", 0, "Half your health, in one slice"], "crabbake": [30, "", 0, "Smoky. A good bit of health"], "pudding": [50, "float", 240, "It moves. So do you, more lightly"], "noodles": [36, "shade", 60, "Black teeth. Nothing notices you"], "tart": [30, "shade", 120, "Dark and sweet. Nothing notices you"],
	"cake": [100, "swift", 300, "A whole cake, and nobody to share it with"], "trailmix": [14, "swift", 120, "Quicker feet"], "sunbroth": [50, "owl", 300, "Like swallowing noon. The dark looks lighter"], "nectartea": [30, "float", 240, "You feel nearly weightless"], "pickles": [22, "", 0, "Sour. Health"], "smokedfish": [36, "", 0, "Tastes like a forest. Health"], "candyapple": [70, "", 0, "It cracks when you bite. Lots of health"],
	"stuffed": [34, "", 0, "Two meals in one. Health"], "beansalad": [20, "", 0, "Fresh. Health"], "refried": [24, "", 0, "Fried, and then fried. Health"], "everything": [100, "mend", 60, "It has everything in it. You feel completely new"], "mooncider": [30, "float", 300, "Nearly weightless, for a good while"], "glowsoup": [10, "owl", 150, "The dark looks lighter"], "sleepsoup": [15, "mend", 45, "Your cuts begin to close"], "beanjam": [18, "", 0, "Odd, but good. Health"],
	"platter": [60, "", 0, "The whole shore at once. More than half your health"], "goostew": [26, "strong", 60, "It fizzes. Your spells hit harder"], "barktonic": [10, "hard", 180, "Your skin goes hard. Half as much hurts you"], "fairycordial": [15, "mend", 90, "Your cuts begin to close"], "sharktonic": [10, "fin", 240, "You can breathe down there, and nothing swims faster"], "quicktonic": [10, "quick", 120, "Spells come back twice as fast"],
	"firefly": [10, "shine", 300, "You are glowing"], "trollbrew": [15, "strong", 150, "Your spells hit much harder"]}
const BOOSTS := {"poison": "Poisoned", "clean": "Squeaky clean. Poison slides off", "party": "Party in the back", "backfire": "Backfire", "decoy": "Out of sight", "swift": "Quick feet", "float": "Weightless", "owl": "Night eyes", "shade": "Unnoticed", "gills": "Gills", "mend": "Mending", "strong": "Strong spells", "hard": "Hard skin", "fin": "Shark swim", "quick": "Quick spells", "shine": "Glowing", "thorns": "Thorns", "stride": "Long steps", "wing": "Wings", "wind": "Fair wind", "runes": "Runes awake", "eclipse": "Eclipse"}
const RECIPES := [ # a, b, result, how many
	["wood", "fiber", "torch", 2], ["stone", "clay", "brick", 4], ["stone", "glowcap", "glowstone", 1], ["berry", "mushroom", "stew", 1],
	["berry", "moonbell", "cordial", 1], ["berry", "glowcap", "syrup", 1], ["fiber", "fiber", "rope", 1], ["rope", "wood", "chair", 1],
	["wood", "stone", "table", 1], ["clay", "clay", "pot", 1], ["pot", "moonbell", "potted", 1], ["ash", "glowcap", "ward", 1],
	["bone", "fiber", "chime", 1], ["rope", "fiber", "rug", 1], ["berry", "clay", "redpaint", 3], ["moonbell", "clay", "bluepaint", 3],
	# saves remember recipes by number, so new ones only ever go on the end
	["berry", "berry", "jam", 1], ["mushroom", "mushroom", "broth", 1], ["berry", "toasted", "skewer", 1], ["stew", "moonbell", "moonstew", 1], ["stew", "glowcap", "nightstew", 1], ["cordial", "syrup", "punch", 1],
	["pot", "glowcap", "glowjar", 1], ["pot", "torch", "firebowl", 1], ["pot", "wood", "barrel", 1], ["wood", "wood", "bench", 1], ["stone", "stone", "stoneseat", 1], ["stone", "bone", "statue", 1], ["rug", "fiber", "bed", 1], ["rug", "bluepaint", "bluerug", 1],
	["moonbell", "moonbell", "moonlamp", 1], ["torch", "ash", "redtorch", 1], ["torch", "moonbell", "bluetorch", 1], ["wood", "bone", "perch", 1],
	["fiber", "clay", "greenpaint", 3], ["ash", "clay", "blackpaint", 3], ["bone", "clay", "whitepaint", 3],
	["redpaint", "fiber", "ribbon", 1], ["glowstone", "moonbell", "crystal", 1], ["glowstone", "ash", "star", 1], ["bone", "mushroom", "eyeball", 1],
	["blueapple", "berry", "pie", 1], ["blueapple", "pot", "cider", 1], ["shadowberry", "glowcap", "shade", 1], ["shadowberry", "clay", "blackpaint", 3], ["blueapple", "clay", "bluepaint", 3],
	["bench", "wood", "trunk", 1], ["sand", "torch", "jar", 2], ["jar", "wood", "jarshelf", 1], ["sand", "clay", "brick", 5],
	["fish", "torch", "grilledfish", 1], ["crabclaw", "pot", "crabsoup", 1], ["fish", "mushroom", "fishstew", 1], ["nectar", "berry", "sweetnectar", 1], ["blobjelly", "berry", "blobjam", 1], ["fairydust", "moonbell", "fairytea", 1], ["brightscale", "berry", "gillcandy", 1], ["beanquill", "redbean", "hotbeans", 1], ["livingbark", "berry", "barktea", 1],
	["purplegoo", "clay", "purplepaint", 3], ["ink", "clay", "blackpaint", 5], ["trolltooth", "clay", "whitepaint", 4], ["yetifur", "fiber", "furrug", 1], ["blackmane", "fiber", "manerug", 1], ["lure", "jar", "anglerlamp", 1], ["sunscale", "jar", "sunjar", 1], ["stormscale", "glowstone", "stormlamp", 1], ["sharktooth", "fiber", "chime", 1], ["livingbark", "fiber", "rope", 3],
	# 2026-12-27
	["coffeebean", "pot", "coffee", 1], ["cocoabean", "pot", "cocoa", 1], ["blackbean", "pot", "beansoup", 1], ["redbean", "mushroom", "chili", 1], ["greenbean", "blueapple", "greenpie", 1], ["cocoabean", "cocoabean", "chocolate", 1], ["chocolate", "berry", "dipped", 1], ["coffee", "chocolate", "mocha", 1], ["fish", "fiber", "reedroll", 1], ["grilledfish", "mushroom", "fishpie", 1], ["crabclaw", "torch", "crabbake", 1], ["blobjelly", "nectar", "pudding", 1], ["ink", "greenbean", "noodles", 1], ["shadowberry", "blueapple", "tart", 1], ["chocolate", "pie", "cake", 1], ["coffeebean", "cocoabean", "trailmix", 2], ["sunscale", "broth", "sunbroth", 1], ["nectar", "moonbell", "nectartea", 1], ["greenbean", "jar", "pickles", 1], ["fish", "livingbark", "smokedfish", 1], ["blueapple", "nectar", "candyapple", 1], ["toasted", "blackbean", "stuffed", 1], ["redbean", "greenbean", "beansalad", 1], ["blackbean", "redbean", "refried", 1], ["stew", "fishstew", "everything", 1], ["cider", "moonbell", "mooncider", 1], ["mushroom", "glowcap", "glowsoup", 1], ["mushroom", "moonbell", "sleepsoup", 1], ["berry", "redbean", "beanjam", 1], ["crabclaw", "fish", "platter", 1], ["purplegoo", "mushroom", "goostew", 1], ["berry", "cocoabean", "dipped", 1], ["crabclaw", "mushroom", "crabsoup", 1], ["fish", "ash", "grilledfish", 1],
	["livingbark", "trolltooth", "barktonic", 2], ["fairydust", "berry", "fairycordial", 1], ["sharktooth", "brightscale", "sharktonic", 2], ["coffee", "fairydust", "quicktonic", 2], ["sunscale", "berry", "firefly", 2], ["trolltooth", "mushroom", "trollbrew", 1],
	["ash", "jar", "firejar", 2], ["purplegoo", "jar", "goojar", 2], ["stormscale", "jar", "stormjar", 2], ["shadowberry", "jar", "smokejar", 1], ["moonbell", "jar", "sleepjar", 1], ["livingbark", "jar", "growjar", 2], ["ink", "jar", "inkjar", 2], ["blobjelly", "jar", "bouncejar", 2], ["beanquill", "rope", "quillball", 2],
	["glowcap", "jar", "lantern", 1], ["nectar", "fiber", "candle", 3], ["bench", "furrug", "fursofa", 1], ["stoneseat", "moonbell", "moonbasin", 1], ["mushroom", "wood", "toadstool", 1], ["beanquill", "wood", "quillpost", 1], ["sharktooth", "wood", "sharkjaw", 1], ["fish", "rope", "fishrack", 1], ["fish", "jar", "fishbowl", 1], ["brightscale", "jar", "brightjar", 1], ["fairydust", "jar", "fairyjar", 1], ["ink", "table", "desk", 1], ["torch", "wood", "campfire", 1], ["sand", "jar", "hourglass", 1], ["pot", "livingbark", "littletree", 1], ["pot", "greenbean", "beanpot", 1], ["barrel", "wood", "crate", 1], ["table", "jar", "potiontable", 1], ["rope", "redpaint", "banner", 1], ["rope", "bluepaint", "bluebanner", 1], ["bed", "yetifur", "furbed", 1], ["bone", "bone", "boneseat", 1], ["chair", "sunscale", "sunthrone", 1], ["blackmane", "wood", "scarebeast", 1], ["trolltooth", "stone", "toothpost", 2], ["glowstone", "wood", "glowpost", 1], ["glowstone", "stone", "stonelamp", 1], ["bone", "glowcap", "bonelamp", 1], ["wood", "clay", "plot", 2],
	["sunscale", "clay", "yellowpaint", 4], ["nectar", "clay", "pinkpaint", 4], ["brightscale", "clay", "tealpaint", 4], ["cocoabean", "clay", "brownpaint", 3], ["whitepaint", "blackpaint", "greypaint", 2], ["redpaint", "yellowpaint", "orangepaint", 2], ["redpaint", "bluepaint", "purplepaint", 2], ["bluepaint", "yellowpaint", "greenpaint", 2], ["redpaint", "whitepaint", "pinkpaint", 2], ["fairydust", "whitepaint", "fairypaint", 3],
	["sand", "ash", "jar", 3], ["livingbark", "clay", "greenpaint", 4], ["beanquill", "fiber", "rope", 2], ["crabclaw", "clay", "brick", 6], ["glowcap", "glowcap", "glowstone", 1], ["blobjelly", "glowstone", "crystal", 1], ["sand", "glowstone", "crystal", 1], ["lure", "glowcap", "glowstone", 4], ["sand", "sand", "stone", 1], ["blackmane", "blackmane", "rope", 4], ["yetifur", "yetifur", "furrug", 1],
	["goblinscale", "berry", "shade", 2], ["goblinscale", "clay", "greenpaint", 5], ["goblinscale", "livingbark", "barktonic", 2], ["goblinscale", "jar", "smokejar", 2], ["goblinscale", "wood", "scarebeast", 1],
	["rope", "bone", "rod", 1], ["rod", "brightscale", "brightrod", 1], ["wood", "brick", "rake", 1], ["rake", "sunscale", "rainrake", 1], ["rake", "fairydust", "fairyrake", 1], ["stone", "rope", "hammer", 1], ["hammer", "stormscale", "stormhammer", 1], ["hammer", "trolltooth", "quakehammer", 1], ["brick", "bone", "wrench", 1], ["wrench", "moonbell", "moonwrench", 1], ["fiber", "berry", "sketchbook", 1], ["stone", "sand", "blankrune", 2], ["jar", "brick", "telescope", 1], ["jar", "jar", "clearlens", 1], ["clearlens", "moonbell", "moonlens", 1], ["moonlens", "fairydust", "starlens", 1], ["candle", "goblinscale", "goblincandle", 2], ["candle", "greenbean", "growcandle", 2], ["candle", "moonbell", "starcandle", 2], ["redflower", "jar", "reddye", 3], ["blueflower", "jar", "bluedye", 3], ["yellowflower", "jar", "yellowdye", 3], ["whiteflower", "jar", "whitedye", 3], ["reddye", "bluedye", "purpledye", 2], ["yellowdye", "bluedye", "greendye", 2], ["reddye", "yellowdye", "orangedye", 2], ["coffeebean", "jar", "blackdye", 3],
	["steelsword", "sunscale", "embersword", 1], ["steelsword", "brightscale", "frostsword", 1], ["steelsword", "stormscale", "stormsword", 1], ["film", "moonbell", "moonfilm", 2], ["film", "fairydust", "fairyfilm", 2], ["lensglass", "redbean", "pinklens", 1], ["lensglass", "glowcap", "nightlens", 1], ["lensglass", "shadowberry", "dreamlens", 1],
	["arrow", "sunscale", "emberarrow", 4], ["arrow", "brightscale", "frostarrow", 4], ["arrow", "stormscale", "stormarrow", 4], ["spear", "moonbell", "homespear", 1], ["spear", "sharktooth", "sharkspear", 1], ["bow", "fairydust", "fairybow", 1], ["hammer", "goblinscale", "greedhammer", 1], ["rake", "livingbark", "vinerake", 1],
	["cactusfruit", "jar", "cactuswater", 1], ["cactusfruit", "berry", "cactusjam", 1], ["cactusfruit", "clay", "pinkpaint", 3], ["cactusfruit", "fiber", "rope", 2], ["gold", "clay", "goldpaint", 4], ["gold", "glowstone", "star", 1], ["gold", "bench", "throne", 1], ["gold", "chime", "shipbell", 1], ["banner", "table", "easel", 1],
	["proudfeather", "cider", "skytonic", 1], ["mullet", "stone", "eaglestatue", 1],
	["lilivine", "lilivine", "rope", 4], ["lilivine", "table", "lilytable", 1], ["sporesac", "jar", "sporejar", 2], ["cleangel", "jar", "soapjar", 2], ["cleangel", "reddye", "whitedye", 1],
	["jar", "berry", "beastjar", 2]]
const PAINT := {"goldpaint": Color(2.1, 1.6, 0.5), "redpaint": Color(1.25, 0.5, 0.45), "bluepaint": Color(0.55, 0.75, 1.4), "greenpaint": Color(0.6, 1.15, 0.5), "blackpaint": Color(0.3, 0.29, 0.34), "whitepaint": Color(1.7, 1.65, 1.55), "purplepaint": Color(0.95, 0.5, 1.35), "yellowpaint": Color(1.7, 1.35, 0.45), "pinkpaint": Color(1.7, 0.85, 1.1), "tealpaint": Color(0.45, 1.25, 1.2), "brownpaint": Color(0.75, 0.52, 0.38), "greypaint": Color(0.85, 0.86, 0.92), "orangepaint": Color(1.6, 0.8, 0.35), "fairypaint": Color(1.75, 1.45, 2.1)}
const DYE := {"reddye": Color(1.45, 0.5, 0.45), "bluedye": Color(0.5, 0.75, 1.5), "yellowdye": Color(1.55, 1.3, 0.45), "whitedye": Color.WHITE, "greendye": Color(0.6, 1.25, 0.5), "purpledye": Color(1.0, 0.55, 1.4), "orangedye": Color(1.6, 0.85, 0.35), "blackdye": Color(0.35, 0.34, 0.4)}
const SPELLS := { # name, glass colour, cooldown, what it does, hunch before you know it, deeds needed
	"split": ["Splitwood", "orange", 0.7, "Left: cut a tree or boulder from afar", "Every tree wants to come apart. Try with your staff.", 1],
	"lift": ["Lift", "violet", 0.3, "Left: float a thing, left again to set it down. Right: throw it", "Small stones feel lighter each time you pick one up.", 4],
	"mold": ["Moldland", "green", 0.25, "Left: raise land. Right: lower it. Shift: make it level", "A boulder is only land that forgot how to bend. Break one.", 1],
	"glow": ["Glow", "gold", 4.0, "Left: a light that follows you. Right: a light that stays", "The mushrooms by the ruin know how to shine.", 3],
	"ember": ["Emberbolt", "red", 0.9, "Left: throw fire. Better right after Glow", "Something still burns where you fell.", 1],
	"home": ["Homeward", "blue", 12.0, "Left: go home. Right: make this house your home", "Four walls and a roof would remember you.", 1],
	"gust": ["Gust", "teal", 2.5, "Left: leap on the wind. Right: a push that shoves things back", "Fall far enough and the air starts talking.", 1],
	"regrow": ["Regrow", "green", 8.0, "Left: bring back what was cut or picked nearby", "Bushes forgive you for berries, after a few handfuls.", 5],
	"toast": ["Hearthhand", "orange", 5.0, "Left: toast the mushrooms and fish you carry", "Carry a mushroom close to a warm fire.", 1],
	# from beasts, plants and old places, 2026-12-27. SUGGESTED names and words, JC has not looked at them yet
	"quills": ["Quillshot", "red", 1.1, "Left: a spread of sharp quills", "Something round rattles in Beanland. Listen to it from close by.", 5],
	"thorns": ["Thorncoat", "red", 26.0, "Left: whatever hits you gets pricked. Then Quillshot, quickly", "Make a Thig angry, and stay near it a moment.", 3],
	"shell": ["Shellback", "orange", 22.0, "Left: a shell that takes the next hits for you", "Something small on the beach carries its house. Watch it hide.", 5],
	"freeze": ["Frostbreath", "blue", 5.0, "Left: freeze a beast, or make a floe on open water", "Cold hands know how. Watch a Yeti, or stand among the ice figures.", 5],
	"storm": ["Stormcall", "gold", 9.0, "Left: lightning where you aim. Better right after a shoving Gust", "Some snakes keep a storm in their skin.", 5],
	"quake": ["Trollstomp", "orange", 7.0, "Left: stamp the ground. From up high it is far worse", "Feel how a troll puts its feet down.", 6],
	"roar": ["Lionsroar", "dark", 18.0, "Left: everything near runs from you", "Something black in the jungle has a bigger voice than yours.", 4],
	"flush": ["Whirlpool", "teal", 16.0, "Left: a spinning pull that drags beasts together", "An old wooden house by a pond still swirls.", 3],
	"ink": ["Inkveil", "violet", 24.0, "Left: a black cloud. Nothing can find you in it", "One pink thing in the ocean hides without moving.", 4],
	"sigh": ["Great Sigh", "blue", 28.0, "Left: beasts nearby stop, and stare at nothing", "Sit with the saddest fish in the sea.", 5],
	"stride": ["Bigstep", "orange", 26.0, "Left: long legs for a while", "Someone very tall walks the pines. Keep him in sight.", 6],
	"moonstep": ["Moonstep", "violet", 30.0, "Left: weigh almost nothing. Then Gust, quickly", "Moonbells hang on nothing much. Pick a few.", 3],
	"gills": ["Fishlung", "teal", 40.0, "Left: breathe under water", "Swim along with a school of fish.", 6],
	"wind": ["Fairwind", "teal", 40.0, "Left: boats go nearly twice as fast", "Steer something that floats.", 20],
	"wing": ["Demonwing", "red", 34.0, "Left: wings. Hold Space to climb", "Get close to what flies at night, and live.", 4],
	"vine": ["Vinegrab", "green", 2.5, "Left: a vine pulls you to where you aim. Right: pulls things to you", "A plant in the overgrown forest reaches for its food.", 4],
	"rush": ["Sharkrush", "blue", 3.0, "Left: shoot forward, on land or in water", "A fin goes round and round, and then it does not.", 4],
	"blink": ["Shadowstep", "violet", 6.0, "Left: be over there instead", "Shadowberries are never quite where you reach.", 3],
	"stalk": ["Beanstalk", "green", 14.0, "Left: a stalk lifts you up. Again: it lets you down", "Someone lived in a bean once. Stand inside it.", 3],
	"bounce": ["Bouncecap", "violet", 6.0, "Left: grow something springy to jump on", "Shroomies bob for a reason.", 5],
	"bridge": ["Lightbridge", "blue", 12.0, "Left: a path of light to where you aim", "There is a castle where nobody can walk. Its halls still can.", 3],
	"flat": ["Flatland", "green", 3.0, "Left: make the ground as level as where you stand", "Raise and lower land often enough and it learns to sit still.", 20],
	"ridge": ["Ridge", "green", 3.0, "Left: raise a wall of earth from you to there. Right: dig a ditch", "Stand in the castle that was made by hand.", 3],
	"hut": ["Raise a Hut", "orange", 10.0, "Left: 26 wood becomes a little house", "Someone built a house in a tree, and was proud of it.", 3],
	"dome": ["Frosthouse", "blue", 24.0, "Left: a house of ice around you. Again: let yourself out", "Sit inside a house of snow.", 3],
	"timber": ["Timber", "orange", 14.0, "Left: every tree around you takes a blow", "An old shack is full of the sound of chopping.", 3],
	"brush": ["Brightbrush", "gold", 0.4, "Left: paint what you built, no paint needed. Right: the next colour", "The brightest fish wear their colours on purpose. Look closely.", 5],
	"furrow": ["Furrow", "green", 2.0, "Left: a garden bed, for one wood", "Pick enough things that grow and you start to see where they would rather be.", 14],
	"rain": ["Raincall", "blue", 14.0, "Left: rain over there. Right: rain on you. Wet beds grow three times as fast", "Sunfish come up to feel the weather. Swim with them.", 5],
	"sow": ["Sow", "green", 5.0, "Left: plant what you carry in every empty bed nearby", "Plant a few by hand first.", 4],
	"sprout": ["Sprout", "red", 10.0, "Left: mushrooms, right there", "Stand inside a house that grew.", 3],
	"fetch": ["Gatherlight", "gold", 9.0, "Left: everything loose or ripe around you flies to you", "Fairies never bend down for anything. Stay close to one.", 5],
	"flare": ["Nightlure", "gold", 20.0, "Left: a great light hangs over you", "Something under the ice carries its own lamp.", 5],
	"mend": ["Mend", "red", 30.0, "Left: close your wounds", "An old church in the jungle remembers being whole.", 3],
	"turnsun": ["Turn the Sun", "gold", 90.0, "Left: on to morning. Right: on to evening", "Tall stones on a grassy field keep the time.", 3],
	"glass": ["Sandglass", "orange", 4.0, "Left: turn sand into glass jars", "Sand wants to be clear. Pick up enough of it.", 6],
	"seek": ["Seekspark", "teal", 8.0, "Left: a spark finds another of what you last picked. Right: something old", "Someone used to learn things in the marsh.", 3],
	"pocket": ["Far Pocket", "violet", 6.0, "Left: open your nearest trunk from anywhere. Right: the next one", "How does a gnome carry all that?", 5],
	"twice": ["Twice", "gold", 40.0, "Left: one more of the last plain thing you picked up", "A ship full of things, and goblins, both know about having more.", 4],
	"potcall": ["Potcall", "dark", 60.0, "Left: a cauldron, here, for a while", "Make twenty different things.", 1],
	"call": ["Come Here", "green", 12.0, "Left: your beasts come to you. Right: they stay where they are", "Ride something with antlers.", 5],
	"echo": ["Echo", "teal", 11.0, "Left: your last spell again, at once", "Win over a bird that repeats things.", 4],
	# from hobbies. SUGGESTED too
	"fishcall": ["Fishcall", "teal", 25.0, "Left: fish jump out of the water nearby, to you", "Catch enough of them and you start to think like one.", 8],
	"runeflare": ["Runeflare", "violet", 45.0, "Left: every rune on your sash counts double for a while", "Carve until your hand knows the way.", 5],
	"helping": ["Helping Hands", "orange", 50.0, "Left: the tool you last used works by itself around you", "Old tools remember being held. Use them often.", 25],
	"starfall": ["Starfall", "gold", 20.0, "Left: stars come down where you aim", "It is drawn in the sky, if you know where the lines go.", 1],
	"comet": ["Comet", "blue", 16.0, "Left: leave the ground, fast, the way you are looking", "Something with a tail is up there, in points of light.", 1],
	"eclipse": ["Eclipse", "dark", 60.0, "Left: the light goes out, and everything that hunts loses you", "There is a door in the stars. It is open.", 1],
	# from dueling, though beasts feel them too. SUGGESTED
	"backfire": ["Backfire", "violet", 13.0, "Left: for a moment, the next thing that hits you goes back where it came from", "Get hit often enough and you learn to see it coming.", 25],
	"fumble": ["Fumble", "orange", 15.0, "Left: whoever you point at drops what they were doing. A wizard cannot cast", "Something had hold of your staff arm. You got it back. Do that again.", 2],
	"snare": ["Snare", "green", 9.0, "Left: a hidden ring on the ground. Whoever steps in it stays there", "Quicksand is very patient.", 1],
	"decoy": ["Decoy", "blue", 26.0, "Left: you walk on, and also you do not. Nothing knows which is you", "Somebody carved you, a long time ago. Go and stand in front of it.", 1],
	"switch": ["Switch Places", "teal", 11.0, "Left: you there, them here", "Step through shadows until distance stops meaning much.", 15],
	# from photography. SUGGESTED too
	"flashbulb": ["Flashbulb", "gold", 14.0, "Left: a burst of light. Whatever looks at you stops, dazzled", "Beasts look different on paper. Collect a few faces.", 3],
	"develop": ["Darkroom", "red", 6.0, "Left: develop your film, right where you stand", "Watch enough pictures come up out of nothing.", 6],
	"stepin": ["Step Inside", "violet", 25.0, "Left: go to where a photograph was taken. Aim at one on a wall", "Bring home pictures from far apart.", 4],
	"thirdeye": ["Third Eye", "teal", 8.0, "Left: your camera floats off and takes one of you", "The camera learns too. Give it enough to look at.", 10],
	"daydream": ["Daydream", "orange", 40.0, "Left: see everything through your lens. Nothing hunts you while you dream", "Every lens remembers another year. Try several.", 4],
	# Ossify's. SUGGESTED
	"horde": ["Little Horde", "red", 45.0, "Left: three little demons fight for you", "Somebody in Hell has far too many of them. Take a few away from him.", 1],
	# for two, and from the Mullet Eagle. SUGGESTED names and words
	"beside": ["By Your Side", "teal", 25.0, "Left: go to a friend, wherever they are. Right: another friend", "You cannot learn this one alone.", 1],
	"party": ["Party in the Back", "orange", 34.0, "Left: for a while, nothing sneaks up behind you. It gets thrown right back", "Someone out there is all business in front. Look at the back.", 5],
	# from the three in JC's notebook. SUGGESTED names and words
	"lilypad": ["Lilypad", "blue", 5.0, "Left: a lily pad opens on the water and holds you up", "Some lily pads sit very still. Too still.", 5],
	"sporecloud": ["Sporecloud", "violet", 11.0, "Left: a cloud of poison spores where you aim", "Something grins in the dark with its tail in the air.", 5],
	"clean": ["Squeaky Clean", "teal", 22.0, "Left: washes off poison, and whatever stands in front of you slips", "Somebody out there takes washing very seriously.", 5]}
const ENERGY := { # name, glass colour, what it is like, better spells, worse spells, gem colour, and how it feels. No words: you are the only one here
	"moon": ["Moon", "violet", "Dreamy and slow to wake", ["glow", "lift", "moonstep", "turnsun", "seek", "sigh"], ["ember", "storm"], "b48cff", {"hello": "%s is cool in your hand, and half asleep", "night": "%s wakes up properly", "hurt": "%s goes cold with worry", "learn": "%s hums a long low note", "home": "%s settles, the way a cat does", "idle": "%s drifts a little to the left"}],
	"cinder": ["Cinder", "red", "Short temper, warm heart", ["ember", "toast", "glass", "roar", "quake", "wing"], ["regrow", "rain", "freeze"], "ff6a3c", {"hello": "%s is hot enough to notice", "night": "%s crackles at the dark", "hurt": "%s is furious", "learn": "%s spits a proud spark", "home": "%s leans towards the fireplace", "idle": "%s taps, impatient"}],
	"moss": ["Moss", "green", "Patient. Likes the rain", ["regrow", "mold", "furrow", "sow", "rain", "sprout", "vine", "stalk"], ["split", "timber"], "8cf06a", {"hello": "%s smells like wet leaves", "night": "%s curls up tight", "hurt": "%s holds on to you", "learn": "%s puts out a tiny bud", "home": "%s takes root for a moment", "idle": "%s turns towards the nearest tree"}],
	"storm": ["Storm", "teal", "Cannot sit still", ["gust", "split", "storm", "rush", "wind", "stride"], ["home", "dome"], "66f2d8", {"hello": "%s makes your hair stand up", "night": "%s flickers, looking for trouble", "hurt": "%s jumps in your grip", "learn": "%s rattles with joy", "home": "%s would rather be outside", "idle": "%s twitches at the wind"}],
	"hollow": ["Hollow", "dark", "Quiet. Remembers places", ["home", "mold", "blink", "ink", "pocket", "echo", "bridge", "dome"], ["glow", "flare"], "78b4ff", {"hello": "%s feels lighter than it should", "night": "%s goes very still, listening", "hurt": "%s makes no sound at all", "learn": "%s echoes", "home": "%s knows this place", "idle": "%s points somewhere, then forgets"}],
	"star": ["Star", "gold", "Proud, and likes to be seen", ["glow", "ember", "flare", "fetch", "brush", "twice", "mend"], ["lift", "ink"], "ffd860", {"hello": "%s gleams as if someone were watching", "night": "%s shines a little harder", "hurt": "%s is offended", "learn": "%s expected nothing less", "home": "%s would like a better shelf", "idle": "%s catches the light on purpose"}]}
const ORDER := ["split", "lift", "mold", "glow", "ember", "home", "gust", "regrow", "toast"] # the first nine
const GROUPS := [["Fighting", "red", ["ember", "quills", "storm", "quake", "freeze", "flush", "roar", "sigh", "thorns", "shell", "ink", "starfall", "eclipse", "horde"]], ["Getting about", "blue", ["gust", "rush", "blink", "vine", "bounce", "stalk", "stride", "moonstep", "wing", "gills", "wind", "home", "comet", "beside"]],
	["Land and building", "orange", ["split", "timber", "lift", "mold", "flat", "ridge", "bridge", "hut", "dome", "brush"]], ["Growing things", "green", ["regrow", "furrow", "sow", "rain", "sprout", "fetch", "fishcall", "helping"]], ["Handy", "gold", ["glow", "flare", "toast", "mend", "glass", "seek", "pocket", "twice", "potcall", "turnsun", "call", "echo", "runeflare"]],
	["Camera", "gold", ["flashbulb", "develop", "stepin", "thirdeye", "daydream"]], ["Dueling", "violet", ["backfire", "fumble", "snare", "decoy", "switch"]], ["From beasts", "dark", ["party", "lilypad", "sporecloud", "clean"]]]

var mats := {}
var texs := {}
var voices: Array[AudioStreamPlayer] = []
var spot := 0
var volume := 0.8
var heard := Callable() # playing together: the others hear it too
var solid: Shader = load("res://shaders/solid.gdshader")

func tex(n: String) -> Texture2D:
	if not texs.has(n): texs[n] = load("res://textures/%s.png" % n)
	return texs[n]
func ui(n: String) -> Texture2D:
	if not texs.has("ui/" + n): texs["ui/" + n] = load("res://ui/%s.png" % n)
	return texs["ui/" + n]

# "leaf_pine*sway" style names carry options, so a model can mix them
func mat(m: String, opts := {}) -> ShaderMaterial:
	var key := m + str(opts)
	if mats.has(key): return mats[key]
	var s := ShaderMaterial.new()
	if m.begins_with("flame"): # drawn by its own shader
		s.shader = load("res://shaders/fire.gdshader")
		for o in opts: if o in ["tint", "front"]: s.set_shader_parameter(o, opts[o])
		s.set_shader_parameter("pale", float(m == "flame_pale")); mats[key] = s; return s
	if m.begins_with("spiral"):
		s.shader = load("res://shaders/spiral.gdshader")
		for o in opts: s.set_shader_parameter(o, opts[o])
		mats[key] = s; return s
	var bits := m.split("*")
	s.shader = solid
	s.set_shader_parameter("tex", tex(bits[0]))
	for i in range(1, bits.size()): s.set_shader_parameter(bits[i], 1.0)
	for o in opts: s.set_shader_parameter(o, opts[o])
	mats[key] = s
	return s

func show_mesh(m: Mesh, parent: Node, at := Vector3.ZERO, far := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m; n.position = at
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if far > 0.0: n.visibility_range_end = far
	parent.add_child(n)
	return n

func sprite(texture: String, size: float, glow := 0.0) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(size * 0.95, size * 1.5) if texture == "flame" else Vector2(size, size)
	var n := MeshInstance3D.new()
	n.mesh = q
	n.material_override = mat(texture, {"bill": 1.0, "glow": glow})
	n.extra_cull_margin = 1.0
	return n

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var a := AudioStreamPlayer.new()
		add_child(a); voices.append(a)

func sfx(n: String, db := 0.0, pitch := 1.0, from := Vector3.INF, ear := Vector3.INF) -> void:
	if heard.is_valid(): heard.call(n, db, pitch, from)
	if from != Vector3.INF and ear != Vector3.INF: db -= from.distance_to(ear) * 0.7
	if db < -45.0: return
	spot = (spot + 1) % voices.size()
	var v := voices[spot]
	v.stream = load("res://sound/%s.wav" % n)
	v.volume_db = db + linear_to_db(maxf(volume, 0.001)); v.pitch_scale = pitch * randf_range(0.96, 1.04)
	v.play()

const SORTS := ["all", "raw", "eat", "place", "paint", "tool", "throw", "part"]
const SORT_NAMES := ["Everything", "Ingredients", "Food", "Furniture", "Paint and dye", "Tools and runes", "Things to throw", "Staff parts"]
var made_ := {}
func sorted_as(k: String, s: String) -> bool:
	if s == "all": return true
	if s != "raw": return ITEMS[k][1] == s or s == "paint" and ITEMS[k][1] == "dye" or s == "tool" and ITEMS[k][1] == "carve"
	if made_.is_empty():
		for r in RECIPES: made_[r[2]] = true
	return ITEMS[k][1] == "" or ITEMS[k][1] == "eat" and not made_.has(k)
func recipe(a: String, b: String) -> int:
	for i in RECIPES.size():
		var r: Array = RECIPES[i]
		if (r[0] == a and r[1] == b) or (r[0] == b and r[1] == a): return i
	return -1
