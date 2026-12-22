local sessions = require("utils/sessions")

-- list of random names for scratch sessions, to avoid collisions with existing sessions
local names = {
    "apple", "brick", "crane", "daisy", "eagle", "flint", "grove", "haste",
    "ivory", "joker", "kneel", "lemon", "mango", "noble", "olive", "pearl",
    "quilt", "raven", "stone", "tiger", "umbra", "vivid", "waltz", "xenon",
    "yacht", "zesty", "amber", "bison", "cedar", "delta", "ember", "fable",
    "glade", "hinge", "input", "jolly", "karma", "llama", "mirth", "nexus",
    "ocean", "plumb", "quest", "ridge", "sable", "thorn", "unity", "viper",
    "whale", "young", "zebra", "aloft", "bloom", "clove", "dwarf", "elbow",
    "frost", "gourd", "hazel", "inlet", "jewel", "knoll", "lunar", "moose",
    "nylon", "orbit", "prism", "quail", "robin", "slate", "tulip", "usher",
    "vapor", "wheat", "yield", "zonal", "acorn", "badge", "cabin", "dingo",
    "elfin", "finch", "gecko", "harpy", "igloo", "jumbo", "kiosk", "lotus",
    "maple", "ninja", "oxide", "pivot", "quirk", "rusty", "spice", "trout",
    "ultra", "venom", "wrist", "yodel", "zippy", "anvil", "brisk", "coral",
    "drift", "epoch", "flame", "gloom", "husky", "index", "jazzy", "kayak",
    "latch", "mocha", "nudge", "oasis", "pixel", "quota", "relic", "shard",
    "token", "uncle", "vault", "wharf", "xylem", "yearn", "zingy", "aroma",
    "bluff", "cider", "dross", "envoy", "fjord", "glint", "hobby", "icing",
    "jetty", "koala", "lyric", "mound", "nerve", "otter", "poppy", "query",
    "rival", "sheen", "trove", "unzip", "vigor", "wooly", "axiom", "bacon",
    "chalk", "dusty", "equal", "fudge", "gamma", "hover", "ionic", "juice",
    "knack", "lilac", "mossy", "notch", "oddly", "plank", "quiet", "roost",
    "swirl", "tango", "upset", "valve", "widow", "yummy", "zloty", "acute",
    "berry", "comet", "dodge", "exile", "fiery", "gypsy", "humid", "ivied",
    "jaunt", "kebab", "lodge", "maize", "nacho", "onion", "pouch", "quack",
    "reedy", "sound", "trail", "umber", "vodka", "wrath", "yeast", "zilch",
}


rex.action({
    name = "session_new_scratchspace",
    title = "New Scratch Session",
    description = "Create a new scratch session",
    keywords = "scratch session temporary tmp",
    run = function()

        local session_name = names[math.random(#names)] .. "-" .. names[math.random(#names)]

        local tempdir = rex.exec({ "mktemp", "-d", "-t", session_name })
        local cwd = (tempdir and tempdir.stdout or ""):gsub("%s+$", "") 


        sessions.create({
            label = " scratch: " .. session_name,
            cwd = cwd,
            log_prefix = "scratchspace",
        })
    end,
})
