script "pLooper";
notify Coolfood;

import <ProfitTracking.ash>
import <TimeTracking.ash>
import <ptrack.ash>

/*
Script dependencies
garbo (with user prompts off)
CONSUME.ash
ptrack.ash
combo
*/

/*
Supports perming skills + using big book of every skill if karma > 2000
Ensures 1 pizza of legend each (some Cs scripts pull)
uses glenn's golden dice for garbo
uses lodestone for garbo
asdon fuels
*/


/*
Hard requirements
- Clan VIP
- stooper
- All CBB recipes
- If own left-hand man, a lavaco lamp
*/

/*
prusias_ploop_homeClan - string
prusias_ploop_garboWorkshed - string
prusias_ploop_workshedItemAfterLoopScript - string
prusias_ploop_garboPostAscendWorkshed - string
prusias_ploop_ascendScript - string
prusias_ploop_loopScriptClan - string - clan to use only while the configured loop script runs. if empty, stays in the home clan
prusias_ploop_nightcapOutfit - string
prusias_ploop_preAscendGarden - string of packet of seeds name. if empty, skips
prusias_ploop_ascensionType - int
prusias_ploop_moonId - int
prusias_ploop_classId - string - class name, exact, lowercase
prusias_ploop_astralPet - string - item name, exact
prusias_ploop_astralDeli - string - item name, exact
prusias_ploop_ascendGender - int
prusias_ploop_yachtzeeOption = boolean

prusias_ploop_pathId = int
prusias_ploop_preAscendAcquireList = string,string...
prusias_ploop_preAscendClanStashAcquireList = string,string...

prusias_ploop_alwaysPvP = boolean
prusias_ploop_leg1PvP = boolean
prusias_ploop_meatGolemMaxPrice = int - maximum Meat to pay for a meat golem for early PvP, empty or 0 disables
prusias_ploop_disableOffhandRemarkable = boolean
prusias_ploop_neverPvpOverride = boolean

prusias_ploop_detectHalloween = boolean
prusias_ploop_tryDmtDupe = boolean
prusias_ploop_dmtDupeItemId = int
prusias_ploop_postRunMoonTune = int
prusias_ploop_optOutSmoking = boolean
prusias_ploop_smokeMessage = string - message for pre-ascension campfire smokes. if empty, uses the default
prusias_ploop_nightcapMPA = int
prusias_ploop_coolerYetiNightcap = boolean - use the Cooler Yeti's adventure boost for the Leg 2 overdrink
prusias_ploop_leg2BorrowedTimeMaxPrice = int - maximum Meat to pay for borrowed time before Leg 2 Garbo, empty or 0 disables
prusias_ploop_garboAdditionalArg = string - requested Garbo arguments; farmingMethod cowo is omitted for a run when The Coral Corral is unavailable
prusias_ploop_runBigPieAsdonPrefuel = boolean - opt in to post-run Asdon pie prefueling for all Garbo modes; defaults to false; pies must cost less than 2500 meat, with caps of 1100 fuel and 20000 meat in pie value per day/ascension; Garbo chooses the driving effect and tops off
prusias_ploop_breakfastAdditionalScript = string
prusias_ploop_preAscendSoybeanFutures = boolean - spend Interesting Coins on soybean futures before ascending, since the coins do not survive the Astral Gash
prusias_ploop_postDayScript = string
prusias_ploop_raffleTicketCount = int - raffle tickets to have bought by the end of the day, 0 or empty to buy none
prusias_ploop_alwaysSteelOrgan = boolean
prusias_ploop_openKnobTreasury = boolean

Smol specific
prusias_ploop_smolNoSaladFork = boolean
prusias_ploop_smolNoFrostyMug = boolean

11037 Leagues Under The Sea specific
prusias_ploop_utsCodpieceCheck = boolean - fill The Eternity Codpiece with five unblemished pearls before ascending into path 55, buying any that are missing at up to valueOfAdventure * 10 * 2 meat each

Script state tracking - must be skipped by save/load
_prusias_ploop_breakfastAugmented - completion flag for supplemental breakfast, reset on rollover and ascension
_prusias_ploop_leg1PearloStage - daily checkpoint for resuming Leg 1 pearl farming
_prusias_ploop_leg1PearloTurns - daily adventure budget from pearlo's profit report
_prusias_ploop_leg2PearloDone - handled the main Leg 2 Pearlo pass this ascension
_prusias_ploop_leg2OverflowPending - daily checkpoint for the diet, outfit restoration, post-day hook, and overflow
_prusias_ploop_leg2RolloverOutfit - exact outfit and familiar to restore after an interrupted nightcap or turn burn
prusias_ploop_leg1PearloFishyBackup - saved pipe count, retrieval settings, and Lutz flag for either leg; no leading underscore so interrupted cleanup can recover the pipe after rollover
_prusias_ploop_got_steel_organ - Only used on leg 2 and reset on ascension/day
_prusias_ploop_cowoAsdonPrefuel - date/ascension, accounted fuel, and reserved pie value shared by all Garbo modes; legacy name retained to preserve interrupted prefueling limits
prusias_ploop_takenFromClanStashItems - items that need to be returned to stash
prusias_ploop_clanStashTakenFrom - return to right clan
prusias_ploop_validSaves - list of valid save states
prusias_ploop_runNextCompletedChunk - last chunk completed by ploop run next
prusias_ploop_runNextDate - date the run next tracker was last updated
*/
boolean [string] skip_props = {
    "_prusias_ploop_breakfastAugmented": true,
    "_prusias_ploop_leg1PearloStage": true,
    "_prusias_ploop_leg1PearloTurns": true,
    "_prusias_ploop_leg2PearloDone": true,
    "_prusias_ploop_leg2OverflowPending": true,
    "_prusias_ploop_leg2RolloverOutfit": true,
    "prusias_ploop_leg1PearloFishyBackup": true,
    "_prusias_ploop_got_steel_organ": true,
    "_prusias_ploop_cowoAsdonPrefuel": true,
    "prusias_ploop_takenFromClanStashItems": true,
    "prusias_ploop_clanStashTakenFrom": true,
    "prusias_ploop_validSaves": true,
    "prusias_ploop_runNextCompletedChunk": true,
    "prusias_ploop_runNextDate": true,
    // Older saves may still contain the retired Pearlo toggles.
    "prusias_ploop_leg1Pearlo": true,
    "prusias_ploop_leg2Pearlo": true
};

// Path IDs that require steel organ pull
boolean[string] steel_organ_paths = {
    "49": true, //smol
    "41": true, //you, robot
    "51": true, //ih8u
    "55": true //11037 Leagues Under The Sea
};

record PloopChunk { string name; string description; };

PloopChunk[int] PLOOP_CHUNKS = {
    new PloopChunk("breakfast", "Sets up leg 1 and runs breakfast."),
    new PloopChunk("leg1garbo", "Runs Garbo before ascension."),
    new PloopChunk("preascend", "Prepares organs and spends remaining adventures and PvP fights before ascension. UTS loops can farm profitable pearls with a wineglass. Opens MayDay supply packages, then spends substats to generate Blood Cubic Zirconia items when available."),
    new PloopChunk("ascend", "Enters Valhalla and starts the configured ascension."),
    new PloopChunk("loopscript", "Runs the configured loop script."),
    new PloopChunk("postscriptprep", "Finishes the run and sets up leg 2. UTS loops without a wineglass run Pearlo after the steel organ."),
    new PloopChunk("leg2garbo", "Pulls from storage and runs Garbo after ascension."),
    new PloopChunk("nightcap", "Uses owned organ capacity gear to nightcap, runs deferred UTS Pearlo with a wineglass, spends Leg 2 rollover overflow, and records the end-of-day ptrack breakpoint.")
};

string filePrefix = "data/ploop/saves/";

string ploopHelpSectionHtml(string title) {
    return "<br><font color=teal><b>" + entity_encode(title) + "</b></font>";
}

void printPloopHelpSection(string title) {
    print_html(ploopHelpSectionHtml(title));
}

string ploopHelpValue(string propertyName) {
    string value = get_property(propertyName);
    if (value == "") return "<font color=teal><b>(empty)</b></font>";
    return "<b>" + entity_encode(value) + "</b>";
}

string ploopHelpEntryHtml(string label, string description) {
    string detail = description == "" ? "" : "<div style=\"margin-left: 16px; margin-top: 0; margin-bottom: 0;\">" + description + "</div>";
    return "<b>" + entity_encode(label) + "</b>" + detail;
}

string ploopHelpOptionHtml(string propertyName, string description) {
    string preference = "<code>" + entity_encode(propertyName) + "</code> = " + ploopHelpValue(propertyName);
    string detail = description == "" ? "" : "<div style=\"margin-left: 16px; margin-top: 0; margin-bottom: 0;\">" + description + "</div>";
    return preference + detail;
}

void listSaves() {
    printPloopHelpSection("Current saves");
    if (get_property("prusias_ploop_validSaves") == "") {
        print_html("<font color=teal><b>(empty)</b></font>");
        return;
    }
    foreach x, it in get_property("prusias_ploop_validSaves").split_string('(?<!\\\\)(, |,)') {
        print_html(ploopHelpEntryHtml(it, ""));
    }
}

void listInitArgs() {
    string [int] properties = {
        "prusias_ploop_pathId",
        "prusias_ploop_ascensionType",
        "prusias_ploop_moonId",
        "prusias_ploop_classId",
        "prusias_ploop_ascendGender",
        "prusias_ploop_astralPet",
        "prusias_ploop_astralDeli",
        "prusias_ploop_ascendScript",
        "prusias_ploop_homeClan",
        "prusias_ploop_loopScriptClan",
        "prusias_ploop_garboWorkshed",
        "prusias_ploop_workshedItemAfterLoopScript",
        "prusias_ploop_garboPostAscendWorkshed",
        "prusias_ploop_garboAdditionalArg",
        "prusias_ploop_preAscendGarden",
        "prusias_ploop_utsCodpieceCheck",
        "prusias_ploop_nightcapOutfit",
        "uts_postLoopFarmPearls",
        "uts_postLoopPrepCodpiece",
        "uts_postLoopRunOutEagleBanish",
        "uts_usePilsners"
    };
    print_html("<b>Current init preferences</b>");
    foreach index, propertyName in properties {
        if (propertyName == "prusias_ploop_pathId") printPloopHelpSection("Ascension");
        if (propertyName == "prusias_ploop_homeClan") printPloopHelpSection("Clans");
        if (propertyName == "prusias_ploop_garboWorkshed") printPloopHelpSection("Garbo and worksheds");
        if (propertyName == "prusias_ploop_preAscendGarden") printPloopHelpSection("Pre-ascension and nightcap");
        if (propertyName == "uts_postLoopFarmPearls") printPloopHelpSection("UnderTheSea");
        print_html(ploopHelpOptionHtml(propertyName, ""));
    }
}

void saveAllProperties(string fileName) {
    string [string] save_to_file;
    
    boolean [string] prop_map =  get_all_properties("prusias_ploop_", false);
    foreach prop, val in prop_map {
        if (skip_props contains prop) {
            continue;
        }
        string value = get_property(prop);
        save_to_file[prop] = value;
    }

    string realFileName = filePrefix + fileName + ".txt";
    if (map_to_file(save_to_file, realFileName)) {
        boolean alreadyExists = false;
        foreach x, it in get_property("prusias_ploop_validSaves").split_string('(?<!\\\\)(, |,)') {
            if (it == fileName) {
                if (!user_confirm("Save state of name " + fileName + " already exists. Are you sure you want to overwrite?") ) {
                    abort("State Save canceled by user.");
                }
                print("Overwriting the save state named " + fileName, "red");
                alreadyExists = true;
                break;
            }
        }
        if (!alreadyExists) {
            if (get_property("prusias_ploop_validSaves") == "") {
                set_property("prusias_ploop_validSaves", fileName);
            } else {
                set_property("prusias_ploop_validSaves", get_property("prusias_ploop_validSaves") + "," + fileName);
            }
        }
        print("Ploop save state successfully created in /" + realFileName, "teal");
    } else {
        print("Error, file was not saved.");
    }
    
}

void loadAllProperties(string fileName) {
    string realFileName = filePrefix + fileName + ".txt";
    string [string] prop_map;
    file_to_map(realFileName, prop_map);
    foreach prop, val in prop_map {
        if (skip_props contains prop) continue;
        print("Setting " + prop + " to " + val);
        set_property(prop, val);
    }
    print("Ploop save state successfully loaded.", "teal");
}

string ploopChunkHelpHtml() {
    buffer output;
    output.append(ploopHelpSectionHtml("Run individual phases") + "<br>");
    output.append("Run phases individually to pause for manual tasks between them.<br>");
    output.append(ploopHelpEntryHtml("ploop run next", "Runs today's next phase in order. <b>prusias_ploop_runNextCompletedChunk</b> stores the last phase completed by this command."));
    foreach index, chunk in PLOOP_CHUNKS {
        output.append(ploopHelpEntryHtml("ploop run " + chunk.name, chunk.description));
    }
    output.append(ploopHelpEntryHtml("ploop knob", "Opens Cobb's Knob Treasury on demand. Requires level 5 and the council's map. Farms the encryption key in the Outskirts if needed (about 11 turns)."));
    return output.to_string();
}

void printPloopChunkHelp() {
    print_html(ploopChunkHelpHtml());
}

boolean isPloopChunk(string name) {
    foreach index, chunk in PLOOP_CHUNKS
        if (chunk.name == name) return true;
    return false;
}

int getPloopChunkIndex(string name) {
    foreach index, chunk in PLOOP_CHUNKS
        if (chunk.name == name) return index;
    return -1;
}

void resetRunNextTrackerIfNeeded() {
    if (get_property("prusias_ploop_runNextDate") != today_to_string()) {
        set_property("prusias_ploop_runNextDate", today_to_string());
        set_property("prusias_ploop_runNextCompletedChunk", "");
    }
}

void ploopHelper() {
    buffer output;
    output.append("<b>pLooper</b>" + "<br>");
    output.append("pLooper runs Garbo, ascends, runs your ascension script, then runs Garbo again.<br>");
    output.append(ploopHelpSectionHtml("Setup - run one init first") + "<br>");
    output.append(ploopHelpEntryHtml("ploop init", "Prompts for a path ID and sets up paths without a dedicated init."));
    output.append(ploopHelpEntryHtml("ploop csinit", "Sets up Community Service (path 25)."));
    output.append(ploopHelpEntryHtml("ploop smolinit", "Sets up A Shrunken Adventurer am I (path 49)."));
    output.append(ploopHelpEntryHtml("ploop utsinit", "Initializes pLooper for 11037 Leagues Under The Sea (pathId 55). Sets the ascension script to <b>UnderTheSea</b>. Recommend running UnderTheSea sim first."));
    output.append(ploopHelpEntryHtml("ploop roboinit", "Sets up You, Robot (path 41)."));
    output.append(ploopHelpEntryHtml("ploop listInitArgs", "Shows current values for preferences set by the init commands."));
    output.append(ploopHelpSectionHtml("Run a full day") + "<br>");
    output.append(ploopHelpEntryHtml("ploop fullday", "Runs the full loop from breakfast to nightcap."));
    output.append(ploopHelpSectionHtml("Run individual phases") + "<br>");
    output.append(ploopHelpEntryHtml("ploop run next", "Runs the next phase tracked for today."));
    output.append(ploopHelpEntryHtml("ploop run help", "Lists individual phases and what they do."));
    output.append(ploopHelpSectionHtml("Pre-ascension acquisition lists") + "<br>");
    output.append(ploopHelpEntryHtml("ploop clearacquirelist", "Clears the custom pre-ascension acquisition list."));
    output.append(ploopHelpEntryHtml("ploop addacquirelist (item name)", "Adds an item to acquire before ascension. Names can contain spaces."));
    output.append(ploopHelpEntryHtml("ploop clearclanstashlist", "Clears the pre-ascension clan stash list."));
    output.append(ploopHelpEntryHtml("ploop addclanstashlist (item name)", "Adds an item to pull before ascension if it's in the clan stash. Names can contain spaces."));
    output.append(ploopHelpSectionHtml("Save and load configurations") + "<br>");
    output.append(ploopHelpEntryHtml("ploop listSaves", "Lists saved configurations from <b>prusias_ploop_validSaves</b>. Manually deleted saves can still appear here."));
    output.append(ploopHelpEntryHtml("ploop save (name)", "Saves your current configuration under this name."));
    output.append(ploopHelpEntryHtml("ploop load (name)", "Loads the named configuration."));
    output.append(ploopHelpSectionHtml("Optional preferences") + "<br>");
    output.append(ploopHelpEntryHtml("ploop options", "Shows optional preferences and their current values."));
    print_html(output.to_string());
    cli_execute("pUpdates check ploop");
}

void optional_help_info() {
    // Print one HTML block: Mafia adds a line break after each print_html call,
    // which otherwise creates an empty line after each indented description.
    buffer output;
    output.append("<b>pLooper options</b><br>Each preference shows its current value. (empty) means no value is set.<br>");
    output.append(ploopHelpSectionHtml("Garbo and loop script") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_garboAdditionalArg", "Extra Garbo arguments, separated by spaces. Init replaces them with your selections. All inits offer cockroach targeting, and <b>utsinit</b> also offers cowo farming."));
    output.append(ploopHelpOptionHtml("prusias_ploop_leg2BorrowedTimeMaxPrice", "Maximum Meat to pay for borrowed time before Leg 2 Garbo. A positive value enables use of an available copy or purchase within the limit. Moves 20 adventures from rollover into today's Garbo. Empty or <b>0</b> disables it."));
    output.append(ploopHelpOptionHtml("prusias_ploop_loopScriptClan", "Clan to use while the ascension script runs. pLoop returns to your home clan afterward. Leave empty to stay there. <b>utsinit</b> prompts for this and recommends <b>Bonus Adventures From Hell</b>."));
    output.append(ploopHelpSectionHtml("Custom scripts") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_breakfastAdditionalScript", "CLI command to run after supplemental breakfast. Runs again after rollover or ascension."));
    output.append(ploopHelpOptionHtml("prusias_ploop_postDayScript", "CLI command to run before the end-of-day ptrack breakpoint."));
    output.append(ploopHelpSectionHtml("Ascension and nightcap") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_preAscendSoybeanFutures", "Set to <b>true</b> to buy as many soybean futures as your Interesting Coins cover before ascension. The food carries over, and the Astral Gash takes any coins left over."));
    output.append(ploopHelpOptionHtml("prusias_ploop_alwaysSteelOrgan", "Set to <b>true</b> to try for a steel organ on any path."));
    output.append(ploopHelpOptionHtml("prusias_ploop_openKnobTreasury", "Set to <b>true</b> to open Cobb's Knob Treasury after the ascension script. Farms the encryption key if needed (about 11 turns)."));
    output.append(ploopHelpOptionHtml("prusias_ploop_postRunMoonTune", "Moon sign ID to tune to after the run if your hewn moon-rune spoon can still tune. Leave empty to skip."));
    output.append(ploopHelpOptionHtml("prusias_ploop_nightcapMPA", "Meat per adventure to pass to CONSUME for nightcap. Empty or <b>false</b> uses <b>valueOfAdventure</b>."));
    output.append(ploopHelpOptionHtml("prusias_ploop_coolerYetiNightcap", "Set to <b>true</b> to use the Cooler Yeti's 400 XP adventure boost for the Leg 2 overdrink when available. <b>garbo_chargeYeti</b> lets Garbo train the familiar."));
    output.append(ploopHelpOptionHtml("prusias_ploop_smokeMessage", "Pre-ascension campfire message. Leave empty for the default. Limit 100 characters. <b>%n</b> becomes the smoke number and <b>&amp;</b> becomes <b>and</b>."));
    output.append(ploopHelpOptionHtml("prusias_ploop_optOutSmoking", "Set to <b>true</b> to skip the four pre-ascension campfire smokes at Getaway Campsite."));
    output.append(ploopHelpOptionHtml("prusias_ploop_disableOffhandRemarkable", "Set to <b>true</b> to skip casting Offhand Remarkable during nightcap setup."));
    output.append(ploopHelpSectionHtml("PvP") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_alwaysPvP", "Set to <b>true</b> to break the Hippy Stone at the start of each leg and run PvP at nightcap. Your items can be looted over rollover."));
    output.append(ploopHelpOptionHtml("prusias_ploop_leg1PvP", "Set to <b>true</b> to break the Hippy Stone before leg 1 Garbo, opening you to looting earlier in the day."));
    output.append(ploopHelpOptionHtml("prusias_ploop_meatGolemMaxPrice", "Maximum Meat to pay for a meat golem when enabling early PvP. A positive value enables installing an owned copy or buying one within the limit. Leg 2 can install it after the run if trading was restricted at the start. Empty or <b>0</b> disables it."));
    output.append(ploopHelpOptionHtml("prusias_ploop_neverPvpOverride", "Set to <b>true</b> to skip pLoop's PvP actions."));
    output.append(ploopHelpOptionHtml("prusias_ploop_useAdvForPvpAtBoxingDaycare", "Set to <b>true</b> to spend 1 adventure on PvP fights at Boxing Daycare."));
    output.append(ploopHelpSectionHtml("Other automation") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_detectHalloween", "Set to <b>true</b> to run <b>freecandy</b> on Halloween. Install and configure it first."));
    output.append(ploopHelpOptionHtml("prusias_ploop_tryDmtDupe", "Set to <b>true</b> for Machine Elf duplication. Your ascension script can use up to 5 DMT free fights. pLoop finishes any remaining fights and takes the choice."));
    output.append(ploopHelpOptionHtml("prusias_ploop_dmtDupeItemId", "ID of the item to duplicate."));
    output.append(ploopHelpOptionHtml("prusias_ploop_raffleTicketCount", "Daily raffle ticket target, including tickets already bought today. Tickets cost 10,000 Meat each. <b>0</b> or empty skips buying."));
    output.append(ploopHelpSectionHtml("A Shrunken Adventurer am I") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_smolNoSaladFork", "Set to <b>true</b> to skip preparing a salad fork before ascending."));
    output.append(ploopHelpOptionHtml("prusias_ploop_smolNoFrostyMug", "Set to <b>true</b> to skip preparing a frosty mug before ascending."));
    output.append(ploopHelpSectionHtml("11037 Leagues Under The Sea") + "<br>");
    output.append(ploopHelpOptionHtml("prusias_ploop_utsCodpieceCheck", "Set to <b>true</b> to fill The Eternity Codpiece with five unblemished pearls before each path 55 ascension. Mounted pearls carry into the run. Missing pearls can cost up to <b>20 × valueOfAdventure</b> Meat each."));
    print_html(output.to_string());
}

string homeClanPrompt = "What is your home clan? The script will ensure you are in this clan before running.";
string gardenPrompt = "What garden do you want to setup before ascending into valhalla? Provide exact name of seeds. Leave blank to ignore.";
string moonPrompt = "Provide the integer id of the moon you want to ascend into. 1-Mongoose;2-Wallaby;3-Vole;4-Platypus;5-Opossum;6-Marmot;7-Wombat;8-Blender;9-Packrat";
string classPrompt = "Provide the exact class name you want to ascend into. Ex: Seal Clubber";
string astralPetPrompt = "Provide the exact name of the astral pet you want to take from valhalla. https://kol.coldfront.net/thekolwiki/index.php/Pet_Heaven";
string astralDeliPrompt = "Provide the exact name of the astral deli item you want to take. astral hot dog dinner;astral six-pack;carton of astral energy drinks";
string genderPrompt = "Provide the integer corresponding to the gender you wish to be! 1 for male, 2 for female.";
string ascendScriptPrompt = "What script should be run after exiting valhalla to finish your run (ex: instantsccs, loopsmol, etc.)? Type just as you would type in the CLI to run the script.";
string loopScriptClanPrompt = "What clan should pLooper join while running your loop script? Bonus Adventures From Hell is recommended for underthesea. Sets prusias_ploop_loopScriptClan. Leave blank to stay in your home clan. Will return to home clan after loop script is done.";
string workshedPrompt = "Leg 1 workshed for Garbo (after rollover, before ascending). Enter the exact item name or leave blank for no swap. Setup asks for Leg 2 later.";
string leg2WorkshedPrompt = "Leg 2 workshed for Garbo (after ascending and finishing your loop script). Enter the exact item name or leave blank for no swap.";
string nightcapOutfitPrompt = "Provide the exact name of the nightcap outfit you will be using.";
string pathIdPrompt = "What path id should be used?";

void promptBasicInitProperties() {
    set_property("prusias_ploop_homeClan", user_prompt(homeClanPrompt));
    set_property("prusias_ploop_garboWorkshed", user_prompt(workshedPrompt));
    set_property("prusias_ploop_preAscendGarden", user_prompt(gardenPrompt));
}

void promptAscensionProperties(string moonQuestion) {
    set_property("prusias_ploop_moonId", user_prompt(moonQuestion));
    set_property("prusias_ploop_classId", user_prompt(classPrompt));
    set_property("prusias_ploop_astralPet", user_prompt(astralPetPrompt));
    set_property("prusias_ploop_astralDeli", user_prompt(astralDeliPrompt));
    set_property("prusias_ploop_ascendGender", user_prompt(genderPrompt));
}

void promptGarboInitProperties(boolean offerCowo) {
    print("This init replaces prusias_ploop_garboAdditionalArg with your selections below. Existing additional arguments will be cleared; declining all options leaves it empty.", "teal");
    string additionalArgs = "";
    if (offerCowo && user_confirm("Use Garbo's cowo farming method (farmingMethod cowo) to farm a higher base Meat Sea zone? If you are low shiny or don't know what cowo is, choose No to skip.")) {
        additionalArgs = "farmingMethod cowo";
    }
    if (user_confirm("Use cockroach as Garbo's copy target (target=\"cockroach\")? You need to own PirateRealm and have lots of copying IotMs. If you don't understand this option, choose No to skip.")) {
        if (additionalArgs != "") additionalArgs += " ";
        additionalArgs += `target="cockroach"`;
    }
    set_property("prusias_ploop_garboAdditionalArg", additionalArgs);
}

void promptPostAscensionProperties(boolean offerCowo) {
    set_property("prusias_ploop_garboPostAscendWorkshed", user_prompt(leg2WorkshedPrompt));
    set_property("prusias_ploop_nightcapOutfit", user_prompt(nightcapOutfitPrompt));
    promptGarboInitProperties(offerCowo);
}

void init() {
    set_property("prusias_ploop_pathId", user_prompt(pathIdPrompt));
    promptBasicInitProperties();
    set_property("prusias_ploop_ascensionType", user_prompt("What type of ascension are you doing? 1-Casual, 2-Normal (or Softcore), 3-Hardcore."));
    promptAscensionProperties(moonPrompt);
    set_property("prusias_ploop_ascendScript", user_prompt(ascendScriptPrompt));
    promptPostAscensionProperties(false);
}

void csInit() {
    promptBasicInitProperties();
    set_property("prusias_ploop_ascensionType", user_prompt("What type of ascension are you doing? 1-Casual, 2-Normal (or Softcore), 3-Hardcore."));
    promptAscensionProperties(moonPrompt);
    set_property("prusias_ploop_ascendScript", user_prompt(ascendScriptPrompt));
    promptPostAscensionProperties(false);
    set_property("prusias_ploop_pathId", "25");
}

void smolInit() {
    promptBasicInitProperties();
    promptAscensionProperties(moonPrompt);
    set_property("prusias_ploop_ascendScript", user_prompt(ascendScriptPrompt));
    promptPostAscensionProperties(false);
    set_property("prusias_ploop_pathId", "49");
    set_property("prusias_ploop_ascensionType", "2");
}

void utsInit() {
    promptBasicInitProperties();
    set_property("prusias_ploop_ascensionType", user_prompt("What type of ascension are you doing? 1-Casual, 2-Normal (or Softcore), 3-Hardcore."));
    promptAscensionProperties(moonPrompt);
    set_property("prusias_ploop_ascendScript", "UnderTheSea");
    set_property("uts_postLoopFarmPearls", "false");
    set_property("uts_postLoopPrepCodpiece", "true");
    set_property("uts_postLoopRunOutEagleBanish", "true");
    set_property("uts_usePilsners", "true");
    set_property("prusias_ploop_loopScriptClan", user_prompt(loopScriptClanPrompt));
    set_property("prusias_ploop_utsCodpieceCheck", user_confirm("Should pLooper guarantee filling The Eternity Codpiece with five unblemished pearls before ascending? Missing pearls may be bought according to the configured price ceiling.") ? "true" : "false");
    promptPostAscensionProperties(true);
    set_property("prusias_ploop_pathId", "55");
}

void robotInit() {
    promptBasicInitProperties();
    promptAscensionProperties("Provide the integer id of the moon you want to ascend into (LoopRobot wants Vole). 1-Mongoose;2-Wallaby;3-Vole;4-Platypus;5-Opossum;6-Marmot;7-Wombat;8-Blender;9-Packrat");
    set_property("prusias_ploop_ascendScript", "looprobot");
    set_property("prusias_ploop_workshedItemAfterLoopScript", user_prompt("After LoopRobot, fill the empty workshed. Enter the exact item name or leave blank. The Leg 2 Garbo swap is a separate prompt."));
    promptPostAscensionProperties(false);
    set_property("prusias_ploop_pathId", "41");
    set_property("prusias_ploop_ascensionType", "2");
}

void shrugAT() {
    cli_execute("shrug Stevedave's Shanty of Superiority");
    cli_execute("shrug Power Ballad of the Arrowsmith");
    cli_execute("shrug The Moxious Madrigal");
    cli_execute("shrug The Magical Mojomuscular Melody");
    cli_execute("shrug Cletus's Canticle of Celerity");
    cli_execute("shrug Jackasses' Symphony of Destruction");
    cli_execute("shrug Brawnee's Anthem of Absorption");
}

boolean needToAcquireItem(item x) {
    print("Testing ownership of " + x);
    return (available_amount(x) + closet_amount(x) + storage_amount(x) == 0);
}

string saucegeyserAll(int round, monster opp, string text) {
    if (have_skill($skill[Saucegeyser]) && my_mp() >= 24) {
        return "skill Saucegeyser";
    } else {
        return "attack";
    }
}

boolean isHalloween() {
    return get_property("prusias_ploop_detectHalloween").to_boolean() && holiday() == "Halloween";
}

void restoreHalloweenMPA() {
    if (get_property("prusias_ploop_preHalloweenMPA") != "" && get_property("valueOfAdventure").to_int() == 9999) {
        set_property("valueOfAdventure", get_property("prusias_ploop_preHalloweenMPA"));
        set_property("prusias_ploop_preHalloweenMPA", "");
    }
}

void unequipFamiliarItem(familiar fam) {
    if (!have_familiar(fam)) {
        return;
    }

    familiar currentFamiliar = my_familiar();
    use_familiar(fam);
    equip($slot[familiar], $item[none]);
    use_familiar(currentFamiliar);
}

void returnClanStashItems() {
    if (get_property("prusias_ploop_takenFromClanStashItems") == "") {
        return;
    }

    cli_execute("/whitelist " + get_property("prusias_ploop_clanStashTakenFrom"));
    cli_execute("outfit Birthday Suit");
    unequipFamiliarItem($familiar[Left-Hand Man]);
    unequipFamiliarItem($familiar[Disembodied Hand]);
    unequipFamiliarItem($familiar[Fancypants Scarecrow]);

    foreach x, it in get_property("prusias_ploop_takenFromClanStashItems").split_string('(?<!\\\\)(, |,)') {
        it = replace_all(create_matcher(`\\\\`, it), "");
        item acquisitionItem = it.to_item();
        cli_execute("refresh stash");
        if (acquisitionItem != $item[none] && !needToAcquireItem(acquisitionItem)) {
            print("Returning " + acquisitionItem.to_string());
            cli_execute("stash put " + acquisitionItem.to_string());
        }
    }

    set_property("prusias_ploop_takenFromClanStashItems", "");
    set_property("prusias_ploop_clanStashTakenFrom", "");
    print("Clan stash items returned to stash");
}

void appendItemToProperty(item it, string propertyName) {
    string itemName = replace_all(create_matcher(",", it.to_string()), "\\\\,");
    string currentValue = get_property(propertyName);
    if (currentValue == "") {
        set_property(propertyName, itemName);
    } else {
        set_property(propertyName, currentValue + ", " + itemName);
    }
}

void addClanStashAcquiredTracking(string itemToAdd) {
    set_property("prusias_ploop_clanStashTakenFrom", get_clan_name());
    item it = itemToAdd.to_item();
    if (it == $item[none]) {
        print("Not a valid item. Double check spelling", "red");
    } else {
        cli_execute("stash take " + it);
        appendItemToProperty(it, "prusias_ploop_takenFromClanStashItems");
    }
}

void dmt_dupe() {
    //prusias_ploop_tryDmtDupe = boolean
    //prusias_ploop_dmtDupeItemId = int
    if (get_property("prusias_ploop_tryDmtDupe").to_boolean() != true || get_property("prusias_ploop_dmtDupeItemId") == "") {
        return;
    }
    print("PLOOP_DUPE: attempting to dmt dupe");
    item itemToDupe = get_property("prusias_ploop_dmtDupeItemId").to_int().to_item();
    cli_execute("acquire 1 " + itemToDupe.to_string());

    print(get_property("lastDMTDuplication"));
    print(get_property("encountersUntilDMTChoice"));
    if (get_property("lastDMTDuplication").to_int() != my_ascensions()) {
        // We can duplicate
        set_property('choiceAdventure1119', '4');
        string itemChoice = "1&iid=" + get_property("prusias_ploop_dmtDupeItemId");
        set_property('choiceAdventure1125', itemChoice);
        cli_execute("/fam machine elf");
        
        while (get_property("encountersUntilDMTChoice").to_int() != 0){
            adv1($location[The Deep Machine Tunnels], -1, "saucegeyserAll");
        }
        int juneCleaverEncounters = get_property("_juneCleaverEncounters").to_int();
        adv1($location[The Deep Machine Tunnels], -1, "");
        if (juneCleaverEncounters != get_property("_juneCleaverEncounters").to_int()) {
            print("PLOOP_DUPE: Cleaver adv likely overrode DMT NC. Rerunning DMT");
            cli_execute("uneffect beaten up");
            adv1($location[The Deep Machine Tunnels], -1, "");
        } 
        set_property('choiceAdventure1119', '1');
    } else
    {
        print("PLOOP_DUPE: Dupe already used");
    }
    if (get_property("lastDMTDuplication").to_int() != my_ascensions()) {
        print("PLOOP_DUPE: duplicate failed somehow","red");
    } else {
	print("PLOOP_DUPE: duplicate success");
	}
}

void usePunchingMirrorForPvp() {
    item mirror = $item[punching mirror];
    if (get_property("_punchingMirrorUsed").to_boolean() || !is_unrestricted(mirror)) return;

    // Retrieve personal copies explicitly so Mafia cannot silently pull a stash copy.
    if (item_amount(mirror) == 0 && get_property("autoSatisfyWithCloset").to_boolean()
            && closet_amount(mirror) > 0) take_closet(1, mirror);
    if (item_amount(mirror) == 0 && can_interact() && get_property("autoSatisfyWithStorage").to_boolean()
            && storage_amount(mirror) > 0) take_storage(1, mirror);
    if (item_amount(mirror) > 0) {
        use(1, mirror);
        return;
    }

    if (!can_interact() || stash_amount(mirror) <= 0) return;
    take_stash(1, mirror);
    if (item_amount(mirror) == 0) return;
    try {
        use(1, mirror);
    } finally {
        put_stash(1, mirror);
        if (item_amount(mirror) > 0)
            print("PLOOP: Could not return the borrowed punching mirror to the clan stash.", "red");
    }
}

void collectBonusPvpFights() {
    if (get_property("prusias_ploop_neverPvpOverride").to_boolean() || !hippy_stone_broken()) return;

    usePunchingMirrorForPvp();
    // Mafia tracks the wrestling mat click under the rumpus room slot number.
    if (!can_interact() || get_property("_clanRumpusSpot5Visited").to_boolean() || get_clan_id() == 0) return;
    visit_url("clan_rumpus.php", false);
    if (!(get_clan_rumpus() contains "Wrestling Mat")) return;

    visit_url("clan_rumpus.php?action=click&spot=5&furni=1", false);
    refresh_status();
}

void installMeatGolemForEarlyPvp() {
    int maxPrice = get_property("prusias_ploop_meatGolemMaxPrice").to_int();
    item golem = $item[meat golem];
    if (maxPrice <= 0 || !is_unrestricted(golem)) return;
    int[item] campground = get_campground();
    if (campground[golem] > 0) return;

    if (item_amount(golem) == 0 && get_property("autoSatisfyWithCloset").to_boolean()
            && closet_amount(golem) > 0) take_closet(1, golem);
    if (item_amount(golem) == 0 && can_interact()) {
        if (storage_amount(golem) > 0) take_storage(1, golem);
        // Mafia's buy() converts the price cap to a Java int.
        else buy(1, golem, min(maxPrice, 2147483647));
    }
    // Require an inventory copy so use() cannot fall back to an uncapped purchase.
    if (item_amount(golem) > 0) {
        if (use(1, golem)) print("Installed a meat golem for PvP.", "teal");
        else print("Could not install a meat golem for PvP.", "orange");
    }
}

void breakPvpStoneEarly(boolean allowLeg1Preference) {
    if (get_property("prusias_ploop_neverPvpOverride").to_boolean() || hippy_stone_broken()) return;
    if (!get_property("prusias_ploop_alwaysPvP").to_boolean()
            && !(allowLeg1Preference && get_property("prusias_ploop_leg1PvP").to_boolean())) return;

    installMeatGolemForEarlyPvp();
    visit_url("peevpee.php?action=smashstone&pwd&confirm=on", true);
}

void prepPvp() {
    if (get_property("prusias_ploop_neverPvpOverride").to_boolean()) {
        print("PLOOP: PVP is disabled by user preference", "red");
        return;
    }
    //break stone
    if (!hippy_stone_broken())
        visit_url("peevpee.php?action=smashstone&pwd&confirm=on", true);
    //get fights
    if (item_amount($item[School of Hard Knocks Diploma]) > 0 && !get_property("_hardKnocksDiplomaUsed").to_boolean()) {
        cli_execute("use School of Hard Knocks Diploma");
    }
    collectBonusPvpFights();

    item fire = $item[CSA fire-starting kit];
    if (item_amount(fire) > 0 && !get_property("_fireStartingKitUsed").to_boolean()) {
        set_property("choiceAdventure595", "1");
        use(1, fire);
    }
    //only do if haven't done yet today
    if (get_property("prusias_ploop_useAdvForPvpAtBoxingDaycare").to_boolean() && my_adventures() > 0 && !get_property("_daycareFights").to_boolean()) {
        visit_url("place.php?whichplace=town_wrong&action=townwrong_boxingdaycare");
        run_choice(3); // go to daycare
        if (get_property("_daycareRecruits").to_int() < 1) {
        run_choice(1); // recruit toddlers for 100 meat
        //run_choice(1); // recruit toddlers for 1000 meat
        }
        if (get_property("_daycareGymScavenges").to_int() < 1) {
        run_choice(2); // free scavenge
        }
        if (hippy_stone_broken()) {
            print("Getting fights", "teal");
        run_choice(4); // get PvP fights (costs an adventure)
        }
        run_choice(5); // exit daycare
        run_choice(4); // exit lobby
    }
}

void runPloopBreakfast(boolean forceMafiaBreakfast) {
    if (forceMafiaBreakfast || !get_property("breakfastCompleted").to_boolean()) {
        pBreakfast();
    }

    string completedProperty = "_prusias_ploop_breakfastAugmented";
    if (get_property(completedProperty).to_boolean()) {
        return;
    }

    //double ice
    if (!to_boolean(get_property("_aprilShower")))
        cli_execute("shower ice");

    //big book
    if (get_property("bankedKarma").to_int() > 2000 && available_amount($item[The Big Book of Every Skill]) > 0) 
        use(1, $item[The Big Book of Every Skill]);

    // mayam calendar
	if (item_amount($item[Mayam Calendar]) > 0) {
		if (get_property("_mayamSymbolsUsed") == "") {
			// yam battery
			cli_execute("mayam rings yam lightning yam clock");
			// stuffed yam stinkbomb
			cli_execute("mayam rings vessel yam cheese explosion");
			// remainder
			if (have_familiar($familiar[chest mimic])) {
				// xp for chest mimic
				use_familiar($familiar[chest mimic]);
				cli_execute("mayam rings fur meat eyepatch yam");
			} else {
				// free rests for cincho/mp
				cli_execute("mayam rings chair meat eyepatch yam");
			}
			
		}
	}

    //pirates bellow
    if (have_skill($skill[Pirate Bellow]) && !get_property("_pirateBellowUsed").to_boolean()) {
        use_skill(1, $skill[Pirate Bellow]);
    }

    // pref for custom script
    if (get_property("prusias_ploop_breakfastAdditionalScript") != "") {
        cli_execute(get_property("prusias_ploop_breakfastAdditionalScript"));
    }

    set_property(completedProperty, true);
}

boolean useCombo(int turns, boolean countFreeWalks) {
    if (turns <= 0) return false;

    if (available_amount($item[Beach Comb]) == 0 && available_amount($item[driftwood beach comb]) == 0) {
        int sandprice = mall_price($item[Grain of sand]) * 3;
        int combPrice = mall_price($item[Piece of driftwood]);
        if (sandprice > 0 && combPrice > 0 && turns > combPrice / sandprice) {
            cli_execute("buy 1 piece of driftwood");
            cli_execute("use piece of driftwood");
        }
    }
    if (available_amount($item[Beach Comb]) > 0 || available_amount($item[driftwood beach comb]) > 0) {
        // Combo counts free walks toward its requested combs.
        int freeWalks = countFreeWalks ? max(0, 11 - get_property("_freeBeachWalksUsed").to_int()) : 0;
        return cli_execute("combo " + (turns + freeWalks));
    }
    return false;
}

boolean useCombo(boolean countFreeWalks) {
    return useCombo(my_adventures(), countFreeWalks);
}

boolean tryInstallInductionOven() {
    item oven = $item[warbear induction oven];
    if (get_property("_workshedItemUsed").to_boolean() || get_workshed() == oven || available_amount(oven) == 0) {
        return false;
    }

    string errorMessage = catch {
        print("Installing warbear induction oven before cooking legend pizzas", "teal");
        use(1, oven);
    };
    if (errorMessage != "") {
        print("WARNING_PLOOP: Failed to install warbear induction oven: " + errorMessage, "yellow");
        return false;
    }

    return get_workshed() == oven;
}

boolean haveAllLegendFoods() {
    return available_amount($item[calzone of legend]) > 0
        && available_amount($item[deep dish of legend]) > 0
        && available_amount($item[pizza of legend]) > 0;
}

void makeLegendFoodIfNeeded(item food) {
    if (available_amount(food) == 0) {
        cli_execute("make " + food);
    }
}

void prepareLegendFoods() {
    int ingredientPrice = 2 * (
        mall_price($item[Yeast of Boris])
        + mall_price($item[Vegetable of Jarlsberg])
        + mall_price($item[St. Sneaky Pete's Whey])
    );

    if (ingredientPrice >= 50 * get_property("valueOfAdventure").to_int()) {
        if (!haveAllLegendFoods()) {
            print("ERROR_PLOOP: T4 CBB foods (pizza of legend, deep dish of legend, calzone of legend) are outside of safe price range. Maybe mall shenanigans?", "red");
            print("Acquire 1 of each and run ploop again to continue.", "red");
            abort();
        }
        return;
    }

    tryInstallInductionOven();
    makeLegendFoodIfNeeded($item[calzone of legend]);
    makeLegendFoodIfNeeded($item[deep dish of legend]);
    makeLegendFoodIfNeeded($item[pizza of legend]);
}

//Gems mounted in The Eternity Codpiece survive the Astral Gash, and 11037 Leagues Under
//The Sea (path 55) blocks pulling the quest items, so five unblemished pearls left in the
//codpiece is how a run starts with the pearls the Nautical Seaceress needs. Top the
//codpiece up before we ascend. Pearls are still farmable in run (one per day from each of
//the five Sea zones), so coming up short warns rather than stopping the loop.
void utsCodpieceCheck() {
    if (!get_property("prusias_ploop_utsCodpieceCheck").to_boolean()) return;
    if (get_property("prusias_ploop_pathId").to_int() != 55) return;

    item pearl = $item[unblemished pearl];
    item cod = $item[The Eternity Codpiece];
    //mafia opens the decorate page out of your inventory, so a codpiece sitting in the
    //closet, in storage or in the clan stash cannot be mounted into. Check what we can
    //actually reach, not what we merely own, or we spend the meat and mount nothing.
    if (item_amount(cod) == 0 && !have_equipped(cod) && closet_amount(cod) > 0)
        take_closet(1, cod);
    if (item_amount(cod) == 0 && !have_equipped(cod) && can_interact() && storage_amount(cod) > 0)
        take_storage(1, cod);
    if (item_amount(cod) == 0 && !have_equipped(cod)) {
        print("ERROR_PLOOP: prusias_ploop_utsCodpieceCheck is set but The Eternity Codpiece is not in your inventory.", "red");
        print_html("Set <b>prusias_ploop_utsCodpieceCheck</b> to false to skip this step");
        abort();
    }

    //mafia learns the codpiece slots from api.php, so resync before counting what is in them
    cli_execute("refresh status");
    int mounted = 0;
    foreach s in $slots[codpiece1, codpiece2, codpiece3, codpiece4, codpiece5] {
        if (equipped_item(s) == pearl)
            mounted = mounted + 1;
    }
    if (mounted >= 5) {
        print("Codpiece already holds five unblemished pearls.", "blue");
        return;
    }

    int needed = 5 - mounted;
    print(`Codpiece holds {mounted} unblemished pearl(s); filling the other {needed} slot(s).`, "blue");

    //never pay for a pearl we already own somewhere else
    if (item_amount(pearl) < needed && closet_amount(pearl) > 0)
        take_closet(min(needed - item_amount(pearl), closet_amount(pearl)), pearl);
    if (item_amount(pearl) < needed && can_interact() && storage_amount(pearl) > 0)
        take_storage(min(needed - item_amount(pearl), storage_amount(pearl)), pearl);

    if (item_amount(pearl) < needed) {
        int toBuy = needed - item_amount(pearl);
        //farming a pearl in run costs about ten turns, so a pearl is worth ten adventures.
        //Buy at up to twice that.
        int maxPrice = get_property("valueOfAdventure").to_int() * 10 * 2;
        //mall_price caches with no age limit, and this decides whether to spend six figures,
        //so insist on a price from within the last day
        int price = mall_price(pearl, 1.0);
        if (maxPrice <= 0) {
            print("ERROR_PLOOP: valueOfAdventure is 0 or less, so there is no ceiling to buy unblemished pearls under.", "red");
        } else if (price <= 0) {
            print("ERROR_PLOOP: no mall price for unblemished pearl, so none were bought.", "red");
        } else if (price >= maxPrice) {
            print(`Unblemished pearls are {price} meat, at or over the {maxPrice} meat ceiling (valueOfAdventure * 10 * 2), so none were bought.`, "red");
            //nothing can be listed for less than it autosells for, so a low valueOfAdventure
            //puts this ceiling out of reach no matter what the market is doing
            if (maxPrice <= autosell_price(pearl))
                print(`No unblemished pearl can be listed below the {autosell_price(pearl)} meat it autosells for, so that ceiling can never be met. Raise valueOfAdventure if you want this to buy.`, "red");
        } else {
            //buy gets the ceiling too, so a price that moves mid purchase cannot beat it.
            //Its limit is inclusive, hence the -1 to stay strictly under the ceiling.
            buy(toBuy, pearl, maxPrice - 1);
        }
    }

    foreach s in $slots[codpiece1, codpiece2, codpiece3, codpiece4, codpiece5] {
        if (equipped_item(s) == pearl)
            continue;
        //equip() acquires a missing gem itself, at mafia's autoBuyPriceLimit rather than
        //ours, so it must never be called without a pearl already in hand
        if (item_amount(pearl) == 0)
            break;
        //a displaced gem goes back to inventory, but an untradeable one that Hagnk's will
        //not hand back (baseball diamond) is out of reach for the whole run, so say so loudly
        if (equipped_item(s) != $item[none])
            print("Prying " + equipped_item(s).to_string() + " out of the codpiece to make room for a pearl.", "red");
        equip(s, pearl);
    }

    mounted = 0;
    foreach s in $slots[codpiece1, codpiece2, codpiece3, codpiece4, codpiece5] {
        if (equipped_item(s) == pearl)
            mounted = mounted + 1;
    }
    if (mounted < 5)
        print(`ERROR_PLOOP: only {mounted} of 5 codpiece slots hold an unblemished pearl. Ascending anyway; the rest have to be farmed in run.`, "red");
    else
        print("Codpiece loaded: five unblemished pearls will carry into the run.", "blue");
}

//Interesting Coins are quest items, so the Astral Gash takes every one still in inventory.
//Soybean futures are the sink: the food carries into the next run's storage. Spending the
//whole balance costs nothing, because a new run hands back 4 coins on its own and they earn
//interest at rollover, so leg 1 of a day is normally holding the 7 one purchase costs.
void preAscendSoybeanFutures() {
    if (!get_property("prusias_ploop_preAscendSoybeanFutures").to_boolean()) return;

    coinmaster shop = $coinmaster[Spend your Interesting Coins];
    item coin = $item[Interesting Coin];
    item futures = $item[soybean futures];

    int coins = item_amount(coin);
    if (coins == 0) return;

    if (!is_accessible(shop)) {
        print(`Holding {coins} Interesting Coin(s) but the coin shop is shut: {inaccessible_reason(shop)}`, "red");
        return;
    }

    //take the cost off the shop row rather than hardcoding 7, so a repricing cannot make us
    //ask for more soybean futures than the coins in hand actually pay for
    int cost = sell_price(shop, futures);
    if (cost <= 0) {
        print("ERROR_PLOOP: no Interesting Coin price for soybean futures, so none were bought.", "red");
        return;
    }

    int toBuy = coins / cost;
    if (toBuy == 0) {
        print(`Holding {coins} Interesting Coin(s), short of the {cost} one soybean futures costs, so they are lost at the Gash.`, "red");
        return;
    }

    int before = item_amount(futures);
    buy(shop, toBuy, futures);
    int bought = item_amount(futures) - before;
    if (bought < toBuy)
        print(`ERROR_PLOOP: bought {bought} of {toBuy} soybean futures; {item_amount(coin)} Interesting Coin(s) are still on hand and will be lost at the Gash.`, "red");
    else
        print(`Bought {bought} soybean futures for {bought * cost} Interesting Coins.`, "blue");
}

void pre_ascend_pulls() {
    //Acquire Potential CS Pulls
    if (get_property("prusias_ploop_ascensionType") == "" || get_property("prusias_ploop_ascensionType").to_int() < 3) {
        prepareLegendFoods();

        if (!have_skill($skill[summon clip art]) && needToAcquireItem($item[borrowed time]))
            cli_execute("acquire 1 borrowed time");
        if (needToAcquireItem($item[non-Euclidean angle]))
            cli_execute("acquire 1 non-Euclidean angle");
        if (needToAcquireItem($item[abstraction: category]))
            cli_execute("acquire 1 abstraction: category");
        if (needToAcquireItem($item[tobiko marble soda]))
            cli_execute("acquire 1 tobiko marble soda");
        if (needToAcquireItem($item[wasabi marble soda]))
            cli_execute("acquire 1 wasabi marble soda");
        if (!get_property("stenchAirportAlways").to_boolean() && needToAcquireItem($item[one-day ticket to Dinseylandfill]))
            cli_execute("acquire 1 one-day ticket to Dinseylandfill");
    }

    //potential smol pulls
    if (get_property("prusias_ploop_pathId") == "49") {
        prepareLegendFoods();

        if (!get_property("prusias_ploop_smolNoSaladFork").to_boolean()) {
            retrieve_item(1, $item[3323]);//salad fork
            if (available_amount($item[3323]) == 0) {
                print("ERROR_PLOOP: Failed to acquire salad fork", "red");
                print_html("You can also set <b>prusias_ploop_smolNoSaladFork</b> to true to skip this step");
                abort();
            }
                
        }
        if (!get_property("prusias_ploop_smolNoFrostyMug").to_boolean()) {
            retrieve_item(1, $item[3324]);//frosty mug
            if (available_amount($item[3324]) == 0) {
                print("ERROR_PLOOP: Failed to acquire frosty mug", "red");
                print_html("You can also set <b>prusias_ploop_smolNoFrostyMug</b> to true to skip this step");
                abort();
            }
                
        }
        
    }

    //Interesting Coins do not survive the Gash, so turn them into food that does
    preAscendSoybeanFutures();

    //pearls for 11037 Leagues Under The Sea, smuggled in via The Eternity Codpiece
    utsCodpieceCheck();

    //custom acquisition list
    foreach x, it in get_property("prusias_ploop_preAscendAcquireList").split_string('(?<!\\\\)(, |,)') {
        it = replace_all(create_matcher(`\\\\`, it), "");
        item acquisitionItem = it.to_item();
        if (acquisitionItem != $item[none] && needToAcquireItem(acquisitionItem)) {
            print("Acquiring " + acquisitionItem.to_string());
            cli_execute("acquire 1 " + acquisitionItem.to_string());
        }
    }
    //clan stash acquisition list prusias_ploop_preAscendClanStashAcquireList
    foreach x, it in get_property("prusias_ploop_preAscendClanStashAcquireList").split_string('(?<!\\\\)(, |,)') {
        it = replace_all(create_matcher(`\\\\`, it), "");
        item acquisitionItem = it.to_item();
        cli_execute("refresh stash");
        if (acquisitionItem != $item[none] && needToAcquireItem(acquisitionItem) && stash_amount(acquisitionItem) > 0) {
            print("Acquiring from stash " + acquisitionItem.to_string());
            addClanStashAcquiredTracking(acquisitionItem.to_string());
        }
    }
}

string defaultSmokeMessage = "Thanks Prusias for writing Ploop!";

//mafia splits the choiceAdventure1394 value on & to find the form fields, so an & in the
//message would break out of it. Everything else gets URL encoded for us and survives as typed.
//The game itself cuts the signal off at 100 characters. Warning here rather than in
//setSmokeMessage so a message set by hand or restored from a save gets flagged too.
string smokeMessage(int smokeNum) {
    string message = get_property("prusias_ploop_smokeMessage");
    if (message == "") {
        message = `{smokeNum} {defaultSmokeMessage}`;
    } else {
        message = message.replace_string("%n", `{smokeNum}`);
    }
    message = message.replace_string("&", "and");
    if (message.length() > 100) {
        print("Smoke signals are capped at 100 characters, so this message gets cut short.", "red");
        message = message.substring(0, 100);
    }
    return message;
}

void ascendToValhalla() {
    pre_ascend_pulls();

    useCombo(false);

    if (!get_property('thoth19_event_list').contains_text("wineglassDone") && !get_property('thoth19_event_list').contains_text("preAscend"))
        addBreakpoint("preAscend");

    if (get_property("getawayCampsiteUnlocked").to_boolean() && get_property("prusias_ploop_optOutSmoking").to_lower_case() != "true") {
        //smoke tax
        int tryNumSmokes = 4;
        if (item_amount($item[stick of firewood]) < tryNumSmokes) {
            cli_execute("buy " + tryNumSmokes + " stick of firewood @250");
        }

        int smoke = 0;
        tryNumSmokes = min(tryNumSmokes,item_amount($item[stick of firewood]));
        cli_execute("acquire " + tryNumSmokes + " stick of firewood");
        while(item_amount($item[stick of firewood]).to_boolean() && smoke < tryNumSmokes) {
		smoke = smoke + 1;
            catch {
                cli_execute("acquire campfire smoke");
                set_property("choiceAdventure1394", "1&message=" + smokeMessage(smoke));
                use(1,$item[campfire smoke]);
            } 
        }
    }


    int deli = get_property("prusias_ploop_astralDeli").to_item().to_int();
	int pet = get_property("prusias_ploop_astralPet").to_item().to_int();
    int type = 2;
    if (get_property("prusias_ploop_ascensionType") != "") {
        type = get_property("prusias_ploop_ascensionType").to_int();
    }
	int moonId = get_property("prusias_ploop_moonId").to_int();//wallaby
    int pathId = 25;//cs
    if (get_property("prusias_ploop_pathId") != "") {
        pathId = get_property("prusias_ploop_pathId").to_int();
    }
	
	int classId = get_property("prusias_ploop_classId").to_class().to_int();
    int gender = get_property("prusias_ploop_ascendGender").to_int(); //1 boy, 2 girl


	if (get_property("csServicesPerformed").split_string(",").count() == 11) {
		print("attempting to enter valhalla");
		visit_url("council.php",false,true);
		visit_url("ascend.php?pwd&action=ascend&confirm=on&confirm2=on",true,true);
	}
	else if (get_property("kingLiberated").to_boolean()) {
		print("attempting to enter valhalla");
		//abort("need url of non-CS ascension location");
		visit_url("",false,true);
		visit_url("ascend.php?pwd&action=ascend&confirm=on&confirm2=on",true,true);
	} else {
        print("attempt to ascend failed");
    }

	if (!visit_url("charpane.php").contains_text("Astral Spirit"))
		abort("failed to get to valhalla");

	//visit_url("afterlife.php?realworld=1",false,true);
	visit_url("afterlife.php?action=pearlygates",false,true);

	//buy things
	if (deli > 0)
		visit_url(`afterlife.php?action=buydeli&whichitem={deli}`,true,true);
	if (pet > 0)
		visit_url(`afterlife.php?action=buyarmory&whichitem={pet}`,true,true);
    //perm things
    //hc perm all the skills; assumes enough karma to cover costs
    string permAll = "sc";
    if (permAll == "hc" || permAll == "sc") {
        buffer buf = visit_url("afterlife.php?place=permery");
        string [int] hcsc = xpath(buf,'//form[@action="afterlife.php"]//input[@name="action"]/@value');
        string [int] perm = xpath(buf,'//form[@action="afterlife.php"]//input[@name="whichskill"]/@value');
        int size = perm.count();
        if (size > 0) {
            print (`Perming all {permAll.to_upper_case()} skills:`,"blue");
            for i from 0 to size-1
                if (hcsc[i] == `{permAll}perm`)
                    visit_url(`afterlife.php?action={permAll}perm&whichskill={perm[i]}`,true,true);
        }
    }
	//ascend
	visit_url(`afterlife.php?pwd&action=ascend&confirmascend=1&whichsign={moonId}&gender={gender}&whichclass={classId}&whichpath={pathId}&asctype={type}&nopetok=1&noskillsok=1&lamesignok=1&lamepatok=1`,true,true);
    if (pathId == 49 || pathId == 41 || pathId == 55) {
        //55 is 11037 Leagues Under The Sea; it opens on a NC that must be cleared
        //manually before the ascension script can start
        visit_url('main.php'); while (handling_choice()) {run_choice(1);}
    }

}

void preCSrun(boolean splitDiet) {
    cli_execute("garden pick");
    if (get_property("prusias_ploop_preAscendGarden") != "")
	if (available_amount(get_property("prusias_ploop_preAscendGarden").to_item()) > 0)
            cli_execute("use " + get_property("prusias_ploop_preAscendGarden"));
    use_familiar($familiar[Stooper]);
    if (available_amount($item[tiny stillsuit]) > 0 || have_equipped($item[tiny stillsuit]))
        cli_execute("drink stillsuit distillate");
    else if (!splitDiet)
        cli_execute("CONSUME ALL VALUE " + (get_property("valueOfAdventure").to_int()));

    

    print("Remember to spend your pvp fights", "fuchsia");
}

boolean yachtzeeAccess() {
    if (can_adventure($location[The Sunken Party Yacht])) return true;
    if (get_property("prusias_ploop_yachtzeeOption").to_boolean()
    && (item_amount($item[jurassic parka]) > 0 || have_equipped($item[jurassic parka]))
    && item_amount($item[Cincho de Mayo]) > 0
    && item_amount($item[Clara's bell]) > 0) {
        if (get_property("_spikolodonSpikeUses").to_int() == 0
        && get_property("_claraBellUsed").to_boolean() == false) {
            if (item_amount($item[one-day ticket to Spring Break Beach]) == 0) 
                cli_execute("buy 1 one-day ticket to Spring Break Beach @600000");
            if (item_amount($item[one-day ticket to Spring Break Beach]) == 0) 
                return false;
            cli_execute("use 1 one-day ticket to Spring Break Beach");
            return true;
        }
    }
    return false;
}

boolean garboDigitizeMismatch() {
    string macroError = get_property("lastMacroError").to_lower_case();
    return macroError.contains_text("expected a digitized ")
        && macroError.contains_text("but encountered something else");
}

void runGarboWithDigitizeRecovery(string command) {
    int maxRecoveries = 2;
    int recoveries = 0;

    while (true) {
        // Do not mistake an error from an earlier Garbo invocation for this failure.
        set_property("lastMacroError", "");
        boolean succeeded = false;
        string errorMessage = catch {
            succeeded = cli_execute(command);
        };
        boolean digitizeMismatch = garboDigitizeMismatch();
        if (succeeded && errorMessage == "" && !digitizeMismatch) return;

        if (!digitizeMismatch) {
            abort("ERROR_PLOOP: Garbo failed: " + (errorMessage != "" ? errorMessage : command));
        }
        if (recoveries >= maxRecoveries) {
            abort("ERROR_PLOOP: Garbo Digitize mismatch persisted after " + maxRecoveries + " recovery attempts.");
        }
        if (handling_choice()) {
            abort("ERROR_PLOOP: Garbo Digitize recovery stopped because a choice is open.");
        }

        recoveries = recoveries + 1;
        print("Recovering Garbo Digitize mismatch (" + recoveries + "/" + maxRecoveries + ").", "orange");
        // Finish only the interrupted fight; do not launch another adventure.
        string recoveryError = catch {
            if (current_round() > 0) run_combat("attack; repeat");
        };
        if (recoveryError != "") {
            abort("ERROR_PLOOP: Garbo recovery combat failed: " + recoveryError);
        }
        if (current_round() > 0 || in_multi_fight() || choice_follows_fight() || handling_choice()) {
            abort("ERROR_PLOOP: Garbo recovery left combat or a choice unfinished. Resolve it before rerunning pLoop.");
        }

        boolean refreshed = false;
        string refreshError = catch {
            refreshed = cli_execute("refresh all");
        };
        if (!refreshed || refreshError != "") {
            abort("ERROR_PLOOP: Could not refresh after Garbo Digitize recovery: " + refreshError);
        }
        print("Retrying Garbo: " + command, "orange");
    }
}

void garboUsage(string x, boolean allowYachtzee, boolean skipDiet) {
	print("trying to run garbo","teal");
    if (have_familiar($familiar[Patriotic Eagle])) {
        if (get_property("_citizenZone") != "Barf Mountain") {
            if (have_effect($effect[citizen of a zone]) > 0) {
                print("uneffecting eagle zone");
                cli_execute("uneffect citizen of a zone");
            }
            set_property("_citizenZone", "");
        }
    }
    shrugAT();
    if (!get_property("_essentialTofuUsed").to_boolean()) {
        if (item_amount($item[essential tofu]) == 0)
            cli_execute("buy 1 essential tofu @" + (get_property("valueOfAdventure").to_int() * 4));
        if (item_amount($item[essential tofu]) >= 1) {
            cli_execute("use essential tofu");
        }
    }
    if (!get_property("_glennGoldenDiceUsed").to_boolean() && available_amount($item[Glenn's golden dice]) > 0)
        cli_execute("use Glenn's golden dice");
    if (!get_property("_lodestoneUsed").to_boolean() && available_amount($item[lodestone]) > 0)
        cli_execute("use lodestone");
    // Let users opt in to candy dishes with the garbo_candydish preference.
    string garboString = "garbo";
    if (allowYachtzee && yachtzeeAccess())
        garboString += " yachtzeechain";
    if (x != "")
        garboString += " " + x;
    string additionalArgs = get_property("prusias_ploop_garboAdditionalArg");
    if (skipDiet) {
        // Replace any saved diet flag while preserving quoted argument values.
        matcher dietFlag = create_matcher("(\"[^\"]*\"|'[^']*')|(?<!\\S)!?nodiet(?:\\s+|$)", additionalArgs);
        additionalArgs = replace_all(dietFlag, "$1");
        additionalArgs = replace_all(create_matcher("^\\s+|\\s+$", additionalArgs), "");
        garboString += " nodiet";
    }
    if (additionalArgs != "") garboString += " " + additionalArgs;
    //Ploop's init sets this exact argument. Keep the saved setting for later legs.
    if (garboString.contains_text(" farmingMethod cowo")) {
        if (!get_property("corralUnlocked").to_boolean()) visit_url("seafloor.php");
        if (!can_adventure($location[The Coral Corral])) {
            garboString = garboString.replace_string(" farmingMethod cowo", "");
            print("PLOOP: The Coral Corral is unavailable; skipping cowo for this Garbo run and using Barf Mountain.", "blue");
        }
    }
    print("Running garbo with " + garboString);
    runGarboWithDigitizeRecovery(garboString);
}

void garboUsage(string x) {
    garboUsage(x, true, false);
}

void prefuelAsdonWithBigPies() {
    if (!get_property("prusias_ploop_runBigPieAsdonPrefuel").to_boolean()) return;
    if (get_workshed() != $item[Asdon Martin keyfob (on ring)] || !can_interact()) return;

    //262 dinner rolls average 1179 fuel. Stay below that, and value even owned
    //pies against the meat cap. Garbo chooses the driving effect and tops off.
    int fuelCap = 1100;
    int meatCap = 20000;
    int piePriceLimit = 2500; //Exclusive; applies to owned pies as well as purchases.
    int maxPieFuel = 200;
    item pie = $item[pie man was not meant to eat];
    //Keep the existing state key so switching modes does not reset the limits.
    string stateProperty = "_prusias_ploop_cowoAsdonPrefuel";
    string scope = today_to_string() + "-" + my_ascensions();
    int accountedFuel = max(0, get_fuel());
    int committedValue = 0;
    string [int] saved = get_property(stateProperty).split_string(":");
    if (count(saved) == 3 && saved[0] == scope) {
        //Previously supplied fuel still counts after Garbo spends it on a buff.
        accountedFuel = max(accountedFuel, saved[1].to_int());
        committedValue = max(0, saved[2].to_int());
    }
    set_property(stateProperty, scope + ":" + accountedFuel + ":" + committedValue);

    //Use the maximum yield, so even a lucky pie cannot exceed the fuel cap.
    while (accountedFuel + maxPieFuel <= fuelCap) {
        int price = mall_price(pie, 0.0);
        if (price >= piePriceLimit) {
            print("Asdon prefueling stopped: pie price is " + price
                + " meat; it must be below " + piePriceLimit + ". Leaving the rest to Garbo.", "blue");
            return;
        }
        if (price <= 0 || price > meatCap - committedValue) {
            print("Asdon prefueling stopped at the pie value limit or an unavailable price; leaving the rest to Garbo.", "blue");
            return;
        }

        int fuelBefore = get_fuel();
        int accountedBefore = accountedFuel;
        //Reserve both allowances BEFORE buying or converting. If execution is
        //interrupted, a rerun retains this reservation rather than paying twice.
        accountedFuel = accountedFuel + maxPieFuel;
        committedValue = committedValue + price;
        set_property(stateProperty, scope + ":" + accountedFuel + ":" + committedValue);

        if (item_amount(pie) == 0 && buy(1, pie, min(price, piePriceLimit - 1)) != 1) {
            print("Asdon prefueling could not buy a pie within its price limit; leaving the rest to Garbo.", "orange");
            return;
        }
        boolean fueled = cli_execute("asdonmartin fuel 1 pie man was not meant to eat");
        int fuelAdded = get_fuel() - fuelBefore;
        if (!fueled || fuelAdded <= 0) {
            print("Asdon prefueling did not confirm a fuel increase; keeping the reservation and leaving the rest to Garbo.", "orange");
            return;
        }

        //A confirmed conversion lets us replace its reservation with the actual
        //yield. Never release the pie value reservation on retries or failures.
        accountedFuel = accountedBefore + fuelAdded;
        set_property(stateProperty, scope + ":" + accountedFuel + ":" + committedValue);
    }
    print("Asdon prefueling finished: " + get_fuel() + " fuel in the tank; "
        + committedValue + " of " + meatCap + " meat in pie value committed. Garbo handles the effect and any top-off.", "blue");
}

void beforeScriptRuns() {
    if (!needToAcquireItem($item[S.I.T. Course Completion Certificate]) && !get_property("_sitCourseCompleted").to_boolean()) {
        if (get_property("choiceAdventure1494") == "" || get_property("choiceAdventure1494") == "0")
            set_property("choiceAdventure1494","2");
        cli_execute("use S.I.T. Course Completion Certificate");
    }
}

void postAscendScriptCleanup() {
    if (get_property("prusias_ploop_garboAdditionalArg").contains_text(`target="cockroach"`) && have_effect($effect[Cowrruption]) >= 15) {
        cli_execute("uneffect Cowrruption");
    }
}

int equippedOrganCapacity(string modifierName) {
    int capacity = 0;
    foreach place in $slots[]
        capacity += numeric_modifier(equipped_item(place), modifierName).to_int();
    return capacity;
}

boolean needsStomachOrSpleenGear() {
    return my_fullness() > fullness_limit() - equippedOrganCapacity("Stomach Capacity")
        || my_spleen_use() > spleen_limit() - equippedOrganCapacity("Spleen Capacity");
}

boolean isUtsAftercore() {
    return get_property("prusias_ploop_pathId") == "55" && get_property("kingLiberated").to_boolean();
}

//can_adventure is already true while holding the key and the map, before the map is used
boolean knobOpen() {
    string quest = get_property("questL05Goblin");
    return quest != "" && quest != "unstarted" && quest != "started";
}

//The Treasury opens with the Knob: the Outskirts' encryption key plus the council's map.
//A new ascension resets the level 5 quest, so this runs once per loop.
void openKnobTreasury() {
    if (knobOpen()) {
        print("The Knob Treasury is already open.", "teal");
        return;
    }

    if (my_level() < 5) {
        print("ERROR_PLOOP: Opening the Knob Treasury needs level 5 for the council's map, but you are level " + my_level() + ".", "red");
        return;
    }
    if (get_property("questL05Goblin") == "unstarted") {
        visit_url("council.php");
    }
    if (item_amount($item[Cobb's Knob map]) == 0) {
        print("ERROR_PLOOP: No Cobb's Knob map, so the Knob Treasury was not opened.", "red");
        return;
    }

    print("Opening the Knob Treasury", "teal");
    item key = $item[Knob Goblin encryption key];
    if (item_amount(key) == 0 && my_adventures() < 11) {
        if (item_amount($item[astral six-pack]) > 0 && !cli_execute("use astral six-pack"))
            print("Could not open the astral six-pack.", "teal");
        if (item_amount($item[astral pilsner]) > 0 && my_inebriety() < inebriety_limit()) {
            if (!cli_execute("cast ode to booze"))
                print("Could not cast The Ode to Booze; drinking without it.", "teal");
            //drinksilent skips mafia's Ode confirm dialog
            if (!cli_execute("drinksilent 1 astral pilsner"))
                print("Could not drink an astral pilsner.", "teal");
        }
    }

    string[int] choices = {111: "3", 113: "2", 118: "1"};
    string[int] savedChoices;
    foreach choice, option in choices {
        savedChoices[choice] = get_property("choiceAdventure" + choice);
        set_property("choiceAdventure" + choice, option);
    }
    try {
        //the key is a delayed noncombat, so this repeats up to the cap.
        //The macro replaces whatever combat script is active, which may only
        //handle another script's monsters.
        int tries = 0;
        while (item_amount(key) == 0 && my_adventures() > 0 && tries < 25) {
            tries += 1;
            if (!adv1($location[The Outskirts of Cobb's Knob], -1, "attack; repeat;")) {
                break;
            }
        }
    } finally {
        foreach choice, option in savedChoices {
            set_property("choiceAdventure" + choice, option);
        }
    }

    if (item_amount(key) == 0) {
        print("ERROR_PLOOP: No Knob Goblin encryption key from The Outskirts of Cobb's Knob, so the Knob Treasury was not opened.", "red");
        return;
    }
    if (!use(1, $item[Cobb's Knob map]) || !knobOpen()) {
        print("ERROR_PLOOP: Could not open the Knob Treasury with Cobb's Knob map.", "red");
    }
}

void enableHalloweenMode() {
    if (!isHalloween() || get_property("valueOfAdventure").to_int() == 9999) {
        return;
    }

    set_property("prusias_ploop_preHalloweenMPA", get_property("valueOfAdventure"));
    set_property("valueOfAdventure", "9999");
}

boolean smolReadyForPrism() {
    string finalQuest = get_property("questL13Final");
    return get_property("prusias_ploop_pathId") == "49"
        && (finalQuest == "step12" || finalQuest == "step13" || finalQuest == "finished");
}

void runBreakfastPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 0) {
        return;
    }

    breakPvpStoneEarly(!halloween);

    use_familiar($familiar[none]);
    runPloopBreakfast(false);
}

string leg1PearloStage = "_prusias_ploop_leg1PearloStage";
string leg1PearloTurns = "_prusias_ploop_leg1PearloTurns";
// Unlike daily checkpoints, this backup must survive rollover to get the pipe back.
string leg1PearloFishyBackup = "prusias_ploop_leg1PearloFishyBackup";

boolean wineglassReady() {
    item glass = $item[Drunkula's wineglass];
    return (item_amount(glass) > 0 || have_equipped(glass)) && can_equip(glass);
}

boolean bringWineglassToInventory() {
    item glass = $item[Drunkula's wineglass];
    if (wineglassReady()) return true;
    if (!can_equip(glass)) return false;
    if (closet_amount(glass) > 0) return take_closet(1, glass) && wineglassReady();
    if (can_interact() && storage_amount(glass) > 0) return take_storage(1, glass) && wineglassReady();
    return false;
}

void restoreLeg1PearloFishy() {
    string backup = get_property(leg1PearloFishyBackup);
    if (backup == "") return;
    string [int] saved = backup.split_string(";");
    if (saved.count() != 5) abort("ERROR_PLOOP: Invalid Leg 1 Fishy backup: " + backup);
    set_property("autoSatisfyWithCloset", saved[2]);
    set_property("autoSatisfyWithStorage", saved[3]);
    // Lutz resets at rollover. Never copy yesterday's used flag into today.
    if (saved[0] == today_to_string()) set_property("_skateBuff1", saved[4]);
    int missing = saved[1].to_int() - item_amount($item[fishy pipe]);
    if (missing > 0 && (!take_closet(missing, $item[fishy pipe])
            || item_amount($item[fishy pipe]) < saved[1].to_int())) {
        abort("ERROR_PLOOP: Could not restore the fishy pipe. The backup is still saved; finish any combat or choice and rerun pLoop.");
    }
    set_property(leg1PearloFishyBackup, "");
}

void runGarboSavingPearloFishy(string args, string nextStage) {
    item pipe = $item[fishy pipe];
    int copies = item_amount(pipe);
    set_property(leg1PearloFishyBackup, today_to_string() + ";" + copies
        + ";" + get_property("autoSatisfyWithCloset")
        + ";" + get_property("autoSatisfyWithStorage") + ";" + get_property("_skateBuff1"));
    try {
        if (copies > 0 && !put_closet(copies, pipe)) abort("ERROR_PLOOP: Could not protect the fishy pipe.");
        if (item_amount(pipe) > 0) abort("ERROR_PLOOP: A fishy pipe remains accessible before Garbo.");
        set_property("autoSatisfyWithCloset", "false");
        set_property("autoSatisfyWithStorage", "false");
        set_property("_skateBuff1", "true");
        if (nextStage == "") garboUsage(args);
        else {
            garboUsage(args, nextStage == "initialDone", false);
            set_property(leg1PearloStage, nextStage);
        }
    } finally {
        restoreLeg1PearloFishy();
    }
}

int[string] profitablePearloZoneTurns(string report) {
    int[string] turns;
    // Mafia's CLI capture wraps colored report lines in HTML.
    report = entity_decode(replace_all(create_matcher("(?i)</?font\\b[^>]*>", report), ""));
    if (report.contains_text("overcapped beyond owned extenders")) return turns;
    // Pair each zone's estimated turns with its own verdict. An obtained pearl
    // can still be marked GO in the report, but can't be farmed again.
    matcher zones = create_matcher("(?m)^[ \\t]*--- ([a-z]+) \\(([^\\r\\n]+)\\) ---[ \\t]*\\R"
        + "(?:(?![ \\t]*---)[^\\r\\n]*\\R)*?[ \\t]*res [^\\r\\n]*?([0-9]+) turns [^\\r\\n]*\\R"
        + "[ \\t]*costs:[^\\r\\n]*\\R[ \\t]*expected profit: [1-9][0-9,]* meat [^\\r\\n]*\\bGO[ \\t]*\\r?$", report);
    while (zones.find()) {
        location zone = zones.group(2).to_location();
        if (zone != $location[none] && can_adventure(zone)) turns[zones.group(1)] = zones.group(3).to_int();
    }
    return turns;
}

int leg1PearloBudget(string report) {
    int turns = 0;
    foreach zone, estimate in profitablePearloZoneTurns(report) turns += estimate;
    return turns > 0 ? turns + 5 : 0;
}

boolean prepareLeg1Pearlo(boolean halloween) {
    string stage = get_property(leg1PearloStage);
    if (stage != "" && stage != "planned") return true;
    if (halloween || !isUtsAftercore() || !git_exists("xn-pearlo-release")
            || !bringWineglassToInventory()) {
        if (stage == "planned") set_property(leg1PearloStage, "");
        return false;
    }
    if (stage == "planned") return true;
    // The second pass owns its diet and turn floor. Garbo rejects duplicate args.
    string additional = get_property("prusias_ploop_garboAdditionalArg");
    if (create_matcher("(?i)(?:^|\\s)(?:!?nodiet(?:\\s|$)|turns(?:[=\\s]|$)|-?[0-9]+(?:\\s|$))", additional).find()) {
        print("Leg 1 pearlo: remove custom Garbo turns/nodiet arguments to let pLoop manage its limited pass.", "orange");
        return false;
    }
    int turns;
    string errorMessage = catch {
        turns = leg1PearloBudget(cli_execute_output("pearlo profit drunk !overcapped !force"));
        if (turns == 0)
            turns = leg1PearloBudget(cli_execute_output("pearlo profit drunk overcapped !force"));
    };
    if (errorMessage != "" || turns == 0) {
        print("Leg 1 pearlo: no profitable unfinished pearl confirmed; running normal Garbo.", "blue");
        if (errorMessage != "") print(errorMessage, "orange");
        return false;
    }
    set_property(leg1PearloTurns, turns);
    set_property(leg1PearloStage, "planned");
    print("Leg 1 pearlo: profitable in the wineglass report; saving Fishy for an estimated " + turns + " adventures including buffer.", "teal");
    return true;
}

void runLeg1GarboPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 0) {
        return;
    }

    breakPvpStoneEarly(!halloween);
    if (my_inebriety() <= inebriety_limit()
            && ((my_adventures() > 0 && my_familiar() != $familiar[Stooper])
                || get_property(leg1PearloStage) == "planned")) {
        if (halloween) {
            cli_execute("CONSUME ALL VALUE 10000");
            if (get_property("prusias_ploop_garboWorkshed") == "") {
                garboUsage("nobarf ascend");
            } else {
                garboUsage(`nobarf ascend workshed="` + get_property("prusias_ploop_garboWorkshed") + `"`);
            }
            cli_execute("freecandy");

            if (my_inebriety() < inebriety_limit()) {
                print("WARNING_PLOOP: Somehow consume + freecandy left empty liver", "red");
            }
        } else {
            string args = "ascend";
            if (get_property("prusias_ploop_garboWorkshed") != "" && !get_property("_workshedItemUsed").to_boolean())
                args += ` workshed="` + get_property("prusias_ploop_garboWorkshed") + `"`;
            if (prepareLeg1Pearlo(halloween)) {
                if (get_property(leg1PearloStage) == "planned") runGarboSavingPearloFishy(args, "initialDone");
            } else {
                garboUsage(args);
            }

            if (my_inebriety() < inebriety_limit()) {
                print("WARNING_PLOOP: Somehow garbo left empty liver", "red");
            }
        }
    }

    string breakpoint = halloween ? "leg1halloween" : "leg1garbo";
    if (!get_property('thoth19_event_list').contains_text(breakpoint)) {
        addBreakpoint(breakpoint);
    }
}

void spendPvpFightsIfNeeded() {
    if (get_property("prusias_ploop_neverPvpOverride").to_boolean()) {
        if (pvp_attacks_left() > 0) print("PLOOP: PVP is disabled by user preference", "red");
        return;
    }
    // The mirror and mat can give us fights even when the starting count is zero.
    collectBonusPvpFights();
    if (pvp_attacks_left() > 0) cli_execute("pvp_mab");
}

void equipOrganExtenders(boolean includeLiverExtenders, boolean includeFoodSpleenExtenders) {
    foreach extender in $items[angelbone totem, devilbone corset, devilbone greaves, angelbone chopsticks, angelbone dice, devilbone rosary] {
        boolean liverExtender = numeric_modifier(extender, "Liver Capacity") > 0;
        if (liverExtender ? !includeLiverExtenders : !includeFoodSpleenExtenders) continue;
        if (have_equipped(extender) || !can_equip(extender)) continue;
        if (item_amount(extender) == 0) {
            if (closet_amount(extender) == 0) continue;
            if (!take_closet(1, extender)) abort("ERROR_PLOOP: Could not retrieve " + extender + " for the organ diet.");
        }
        slot place = to_slot(extender);
        if (place == $slot[acc1]) {
            // Keep the capacity accessories already equipped.
            foreach candidate in $slots[acc3, acc2, acc1] {
                if (!($items[angelbone chopsticks, angelbone dice, devilbone rosary] contains equipped_item(candidate))) {
                    place = candidate;
                    break;
                }
            }
        }
        if (!equip(place, extender)) abort("ERROR_PLOOP: Could not equip " + extender + " for the organ diet.");
    }
}

item[slot] saveEquippedGear() {
    item[slot] gear;
    foreach place in $slots[hat, weapon, off-hand, back, shirt, pants, acc1, acc2, acc3]
        gear[place] = equipped_item(place);
    return gear;
}

void restoreEquippedGear(item[slot] gear) {
    if (weapon_hands(gear[$slot[weapon]]) > 1 && equipped_item($slot[off-hand]) != $item[none]
            && !equip($slot[off-hand], $item[none]))
        abort("ERROR_PLOOP: Could not clear the off-hand to restore equipment.");
    if (weapon_hands(equipped_item($slot[weapon])) > 1 && gear[$slot[off-hand]] != $item[none]
            && !equip($slot[weapon], $item[none]))
        abort("ERROR_PLOOP: Could not clear the weapon slot to restore equipment.");
    foreach place, piece in gear {
        if (equipped_item(place) != piece && !equip(place, piece))
            abort("ERROR_PLOOP: Could not restore the " + place + " slot.");
    }
}

boolean ploopEncounterPending();

string nightcapDietCommand(boolean liverOnly) {
    return liverOnly ? "CONSUME ORGANS 0 " + max(0, inebriety_limit() - my_inebriety()) + " 0" : "CONSUME ALL";
}

boolean coolerYetiNightcapEligible() {
    if (!get_property("prusias_ploop_coolerYetiNightcap").to_boolean()) return false;
    string mode = get_property("coolerYetiMode");
    familiar yeti = $familiar[Cooler Yeti];
    return mode == "adventures" || (mode == "" && have_familiar(yeti) && is_unrestricted(yeti) && yeti.experience >= 400);
}

string checkCoolerYetiNightcap(boolean activate) {
    if (ploopEncounterPending()) return "";

    familiar previous = my_familiar();
    item previousGear = equipped_item($slot[familiar]);
    boolean gearLocked = previous != $familiar[Cooler Yeti] && is_familiar_equipment_locked();
    string result;
    try {
        // A locked familiar item would otherwise move onto the Yeti.
        if (gearLocked) lock_familiar_equipment(false);
        if ((!gearLocked || !is_familiar_equipment_locked()) && use_familiar($familiar[Cooler Yeti])) {
            visit_url("main.php?talktoyeti=1", false);
            if (activate && handling_choice() && last_choice() == 1560
                    && available_choice_options() contains 2) {
                run_choice(2);
                // Mafia records the submitted option. Reopen the chat if
                // needed to verify the server actually queued the boost.
                if (!ploopEncounterPending()) visit_url("main.php?talktoyeti=1", false);
            }
            if (handling_choice() && last_choice() == 1560) {
                if (get_property("coolerYetiMode") == "adventures") result = "adventures";
                else if (!activate && available_choice_options() contains 2) result = "offered";
                run_choice(1);
            }
        }
    } finally {
        if (ploopEncounterPending())
            abort("ERROR_PLOOP: Finish the current encounter before rerunning ploop run nightcap.");
        if (my_familiar() != previous && !use_familiar(previous))
            abort("ERROR_PLOOP: Could not restore the nightcap familiar after talking to the Cooler Yeti.");
        if (equipped_item($slot[familiar]) != previousGear && !equip($slot[familiar], previousGear))
            abort("ERROR_PLOOP: Could not restore the nightcap familiar equipment after talking to the Cooler Yeti.");
        if (gearLocked && !is_familiar_equipment_locked()) {
            lock_familiar_equipment(true);
            if (!is_familiar_equipment_locked())
                abort("ERROR_PLOOP: Could not restore the familiar equipment lock after talking to the Cooler Yeti.");
        }
    }
    return result;
}

boolean coolerYetiPreviewIsSafe(string report) {
    matcher plan = create_matcher("Your ideal diet: ([^\\r\\n<]+)", report);
    if (!plan.find()) return false;
    int liverRoom = inebriety_limit() - my_inebriety();
    boolean foundDrink;
    foreach index, action in entity_decode(plan.group(1)).split_string(";\\s*") {
        // Food can reopen liver, and the fork/mug maximizer can strip liver gear.
        if (action.starts_with("eat ") || (action.starts_with("maximize ") && equippedOrganCapacity("Liver Capacity") > 0))
            return false;
        if (!action.starts_with("drinksilent ")) continue;
        string drink = action.substring(length("drinksilent "));
        if (create_matcher("^[0-9]+\\s", drink).find()) return false;
        item booze = drink.to_item();
        if (booze == $item[Frosty's frosty mug]) continue;
        if (foundDrink || booze.inebriety <= liverRoom || booze.adventures == "0") return false;
        foundDrink = true;
    }
    return foundDrink;
}

string prepareCoolerYetiNightcap(boolean liverOnly, int mpa) {
    boolean queued = get_property("coolerYetiMode") == "adventures";
    // A visit with a different boost queued can leave Mafia's daily flag set.
    if (!queued && get_property("_coolerYetiAdventures").to_boolean()) {
        string liveOffer = checkCoolerYetiNightcap(false);
        if (liveOffer == "") return "";
        queued = liveOffer == "adventures";
    }

    if (liverOnly && !needsStomachOrSpleenGear()) {
        // Keep stock CONSUME's optional cleaners from filling expanded
        // capacity already worn in the rollover outfit.
        foreach place in $slots[hat, weapon, off-hand, back, shirt, pants, acc1, acc2, acc3] {
            item worn = equipped_item(place);
            if ((numeric_modifier(worn, "Stomach Capacity") > 0 || numeric_modifier(worn, "Spleen Capacity") > 0)
                    && !equip(place, $item[none]))
                abort("ERROR_PLOOP: Could not clear " + worn + " for the liver-only nightcap.");
        }
    }

    item shotglass = $item[mime army shotglass];
    if (!queued && (!liverOnly || my_inebriety() < inebriety_limit()
            || (item_amount(shotglass) > 0 && !get_property("_mimeArmyShotglassUsed").to_boolean()))) {
        if (!cli_execute(nightcapDietCommand(liverOnly) + " VALUE " + mpa))
            abort("ERROR_PLOOP: CONSUME stopped while filling organs before the Cooler Yeti nightcap. Rerun ploop run nightcap.");
        equipOrganExtenders(true, !liverOnly);
    }
    if (my_inebriety() > inebriety_limit()) return "";

    // A new boost waits for full liver. A queued one can go on a single
    // drink that exceeds any remaining room, such as after equipping Stooper.
    if ((queued || my_inebriety() == inebriety_limit())
            && (item_amount(shotglass) == 0 || get_property("_mimeArmyShotglassUsed").to_boolean())) {
        string command = "CONSUME ORGANS 0 0 0 NIGHTCAP VALUE " + mpa;
        if (coolerYetiPreviewIsSafe(cli_execute_output(command + " SIM"))
                && checkCoolerYetiNightcap(!queued) == "adventures") {
            print("Leg 2: using the Cooler Yeti boost for the nightcap.", "teal");
            return command;
        }
    }
    if (get_property("coolerYetiMode") == "adventures")
        abort("ERROR_PLOOP: The Cooler Yeti boost is queued, but CONSUME could not confirm a safe overdrink. Check the diet, liver gear, and shotglass before rerunning ploop run nightcap.");
    return "";
}

void consumeNightcapDiet(string checkpoint, string stage, string nextStage, int mpa, boolean resuming) {
    string resumeCommand = checkpoint == leg1PearloStage ? "ploop run preascend" : "ploop run nightcap";
    boolean liverOnly = stage == "liver";
    item[slot] originalGear = saveEquippedGear();
    try {
        if (liverOnly && have_familiar($familiar[Stooper]) && my_familiar() != $familiar[Stooper]
                && !use_familiar($familiar[Stooper]))
            abort("ERROR_PLOOP: Could not equip Stooper for the nightcap.");
        equipOrganExtenders(true, !liverOnly);
        if (my_inebriety() > inebriety_limit() && !resuming)
            abort("ERROR_PLOOP: Nightcap started overdrunk at " + my_inebriety() + "/" + inebriety_limit() + ".");
        if (stage != "") set_property(checkpoint, stage);
        boolean consumed = true;
        string command;
        if (checkpoint != leg1PearloStage && my_inebriety() <= inebriety_limit()
                && (coolerYetiNightcapEligible() || (resuming && get_property("coolerYetiMode") == "adventures")))
            command = prepareCoolerYetiNightcap(liverOnly, mpa);
        if (my_inebriety() <= inebriety_limit()) {
            if (command == "") command = nightcapDietCommand(liverOnly) + " NIGHTCAP VALUE " + mpa;
            consumed = cli_execute(command);
            // Verify with the same liver capacity available to CONSUME.
            if (have_familiar($familiar[Stooper]) && !use_familiar($familiar[Stooper]))
                abort("ERROR_PLOOP: Could not verify the nightcap with Stooper.");
            equipOrganExtenders(true, !liverOnly);
        }
        if (my_inebriety() <= inebriety_limit())
            abort("ERROR_PLOOP: CONSUME did not leave you overdrunk. Check the diet and rerun " + resumeCommand + ".");
        if (stage != "") set_property(checkpoint, nextStage);
        if (!consumed)
            abort("ERROR_PLOOP: CONSUME stopped after overdrinking. Check its output and rerun " + resumeCommand + ".");
    } finally {
        restoreEquippedGear(originalGear);
    }
}

// Use the same compatible extender set pearlo prefers in wineglass mode.
void equipLeg1PearloOrgans() {
    item glass = $item[Drunkula's wineglass];
    if (!wineglassReady()) abort("ERROR_PLOOP: Put an equippable Drunkula's wineglass in inventory to resume Leg 1.");
    if (!have_equipped(glass)) {
        if (weapon_hands(equipped_item($slot[weapon])) > 1 && !equip($slot[weapon], $item[none]))
            abort("ERROR_PLOOP: Could not clear the weapon slot for the wineglass.");
        if (!equip($slot[off-hand], glass)) abort("ERROR_PLOOP: Could not equip the wineglass.");
    }
    equipOrganExtenders(false, true);
    if (my_fullness() > fullness_limit() || my_spleen_use() > spleen_limit())
        abort("ERROR_PLOOP: Equipped organ capacity is too low to adventure. Restore the required gear and rerun preascend.");
}

string foodSpleenDiet() {
    return "CONSUME ORGANS " + max(0, fullness_limit() - my_fullness()) + " 0 "
        + max(0, spleen_limit() - my_spleen_use());
}

void consumeFoodSpleenDiet(int mpa, string resumeChunk) {
    if (!cli_execute(foodSpleenDiet() + " VALUE " + mpa))
        abort("ERROR_PLOOP: The stomach and spleen diet stopped. Check CONSUME and rerun ploop run " + resumeChunk + ".");
}

int leg1ExpandedDietYield() {
    item[slot] originalGear = saveEquippedGear();
    int adventures;
    try {
        equipOrganExtenders(false, true);
        if (fullness_limit() > my_fullness() || spleen_limit() > my_spleen_use()) {
            string report = cli_execute_output(foodSpleenDiet() + " SIM");
            matcher yield = create_matcher("Adventure yield should be roughly ([0-9,]+)-[0-9,]+", report);
            if (!yield.find()) abort("ERROR_PLOOP: Could not read the expanded CONSUME simulation. Rerun preascend after checking CONSUME.");
            string minimumYield = yield.group(1);
            string digits = replace_string(minimumYield, ",", "");
            adventures = to_int(digits);
        }
    } finally {
        restoreEquippedGear(originalGear);
    }
    return adventures;
}

boolean ploopEncounterPending() {
    return current_round() > 0 || handling_choice() || in_multi_fight() || choice_follows_fight();
}

boolean runPearloPass(string command, string resumeChunk) {
    if (my_adventures() <= 0) return true;
    boolean completed = cli_execute(command);
    if (ploopEncounterPending() || have_effect($effect[Beaten Up]) > 0)
        abort("ERROR_PLOOP: Check the last Pearlo encounter before rerunning ploop run " + resumeChunk + ".");
    return completed;
}

boolean attackAt(location farm) {
    if (!can_adventure(farm) || ploopEncounterPending()
            || have_effect($effect[Beaten Up]) > 0 || my_fullness() > fullness_limit()
            || my_spleen_use() > spleen_limit()
            || (my_inebriety() > inebriety_limit() && !have_equipped($item[Drunkula's wineglass])))
        abort("ERROR_PLOOP: Cannot safely spend turns at " + farm + " in the current equipment or character state.");
    int before = my_adventures();
    if (!adv1(farm, -1, "attack; repeat;") || ploopEncounterPending()
            || have_effect($effect[Beaten Up]) > 0 || get_property("lastEncounter") == "Food Coma") {
        abort("ERROR_PLOOP: Turn burn stopped at " + farm + ". Check the encounter before rerunning pLoop.");
    }
    return my_adventures() < before;
}

void burnLeg1PearloLeftovers() {
    // Garbo's outfits forbid organ extenders. While over capacity, spend the
    // remaining turns with legal wineglass gear and an explicit attack macro.
    location farm = $location[Barf Mountain];
    if (!can_adventure(farm)) {
        print("Leg 1 pearlo: Barf Mountain is unavailable. Trying combo for the remaining adventures.", "teal");
        string comboError = catch {
            useCombo(true);
        };
        if (ploopEncounterPending()) {
            abort("ERROR_PLOOP: Finish the combat or choice left by combo, then rerun preascend.");
        }
        if (my_adventures() == 0) return;
        if (comboError != "") print("Leg 1 pearlo: combo stopped: " + comboError, "orange");

        // The Warren needs neither a charter nor underwater breathing gear.
        farm = $location[The Dire Warren];
        if (!can_adventure(farm)) {
            abort("ERROR_PLOOP: Combo left adventures unspent and The Dire Warren is unavailable. Spend the remaining turns with the organ gear and wineglass equipped, then rerun preascend.");
        }
    }
    print("Leg 1 pearlo: burning " + my_adventures() + " leftover adventures at " + farm + " with organ gear equipped.", "teal");
    int freeEncounters = 0;
    while (my_adventures() > 0) {
        equipLeg1PearloOrgans();
        if (!can_adventure(farm) || have_effect($effect[Beaten Up]) > 0 || !restore_hp(my_maxhp()))
            abort("ERROR_PLOOP: Cannot burn Leg 1 turns safely at " + farm + ".");
        if (attackAt(farm)) freeEncounters = 0;
        else if (++freeEncounters >= 3)
            abort("ERROR_PLOOP: Three consecutive encounters at " + farm + " spent no adventures. Check the last encounter before rerunning preascend.");
    }
}

void runLeg1PearloPreAscend() {
    string stage = get_property(leg1PearloStage);
    if (stage == "done") return;
    if (stage == "planned") abort("ERROR_PLOOP: Finish the first Garbo pass with ploop run leg1garbo before continuing to preascend.");
    if (current_round() > 0 || handling_choice() || in_multi_fight() || choice_follows_fight())
        abort("ERROR_PLOOP: Finish the current combat or choice before resuming Leg 1 pearlo.");
    if (!wineglassReady()) abort("ERROR_PLOOP: Bring Drunkula's wineglass back to inventory before resuming Leg 1 pearlo.");

    if (stage == "initialDone") {
        // Record the start before CONSUME; the live liver check avoids a second
        // nightcap if the drink succeeded just before an interruption.
        set_property(leg1PearloStage, "liver");
        if (my_inebriety() == inebriety_limit() && my_familiar() != $familiar[Stooper]) preCSrun(true);
        stage = "liver";
    }
    if (stage == "liver" || stage == "nightcapping") {
        // An older checkpoint may already have landed its nightcap at the lower limit.
        if (stage == "nightcapping" && my_inebriety() > inebriety_limit())
            set_property(leg1PearloStage, "nightcapped");
        else
            consumeNightcapDiet(leg1PearloStage, "liver", "nightcapped", get_property("valueOfAdventure").to_int() / 2, true);
        stage = "nightcapped";
    }
    if (stage == "nightcapped") {
        int dietYield = leg1ExpandedDietYield();
        int needed = get_property(leg1PearloTurns).to_int();
        int reserve = max(0, needed - dietYield);
        if (my_adventures() > reserve && !needsStomachOrSpleenGear()) {
            int firstPearl;
            foreach zone, estimate in profitablePearloZoneTurns(cli_execute_output("pearlo profit drunk !overcapped !force")) {
                if (firstPearl == 0 || estimate < firstPearl) firstPearl = estimate;
            }
            // Keep enough for one pearl before relying on turns from the expanded diet.
            if (firstPearl > 0) reserve = max(reserve, firstPearl + 5);
        }
        print("Leg 1 pearlo: keeping " + reserve + " adventures before the expanded diet (estimated minimum yield " + dietYield + ").", "teal");
        if (my_adventures() > reserve && !needsStomachOrSpleenGear()) {
            // An absolute floor stays valid across Garbo's Digitize retries.
            string limit = reserve > 0 ? " turns=-" + reserve : "";
            runGarboSavingPearloFishy("ascend nodiet" + limit, "limitedDone");
        } else {
            set_property(leg1PearloStage, "limitedDone");
        }
        stage = "limitedDone";
    }
    if (stage == "limitedDone") {
        if (!needsStomachOrSpleenGear()
                && !runPearloPass("pearlo !overcapped !force !strand halt=0", "preascend"))
            print("Leg 1 Pearlo stopped before the expanded diet. Checking the remaining pearls.", "orange");
        set_property(leg1PearloStage, "checkingPearls");
        stage = "checkingPearls";
    }
    if (stage == "checkingPearls") {
        // Reprice unfinished pearls after Garbo and the first Pearlo pass.
        string report = cli_execute_output("pearlo profit drunk overcapped !force");
        if (leg1PearloBudget(report) == 0) {
            print("Leg 1 Pearlo: no profitable unfinished zone; skipping the expanded diet.", "blue");
            set_property(leg1PearloStage, "pearlsDone");
            stage = "pearlsDone";
        } else {
            set_property(leg1PearloStage, "expanding");
            stage = "expanding";
        }
    }
    if (stage == "expanding") {
        equipLeg1PearloOrgans();
        if (my_inebriety() <= inebriety_limit())
            abort("ERROR_PLOOP: Leg 1 is no longer overdrunk; check the wineglass setup before resuming.");
        if (my_fullness() < fullness_limit() || my_spleen_use() < spleen_limit())
            consumeFoodSpleenDiet(get_property("valueOfAdventure").to_int(), "preascend");
        set_property(leg1PearloStage, "dietDone");
        stage = "dietDone";
    }
    if (stage == "dietDone") {
        equipLeg1PearloOrgans();
        if (my_inebriety() <= inebriety_limit())
            abort("ERROR_PLOOP: Leg 1 is no longer overdrunk; check the wineglass setup before resuming.");
        if (!runPearloPass("pearlo overcapped !force !strand halt=0", "preascend"))
            abort("ERROR_PLOOP: Leg 1 pearlo stopped. Rerun preascend to resume with the unfinished pearls.");
        set_property(leg1PearloStage, "pearlsDone");
        stage = "pearlsDone";
    }
    if (stage != "pearlsDone") abort("ERROR_PLOOP: Unknown Leg 1 pearlo checkpoint: " + stage);
    if (my_adventures() > 0) {
        equipLeg1PearloOrgans();
        if (needsStomachOrSpleenGear()) burnLeg1PearloLeftovers();
        else garboUsage("ascend nodiet", false, false);
    }
    if (my_adventures() > 0) abort("ERROR_PLOOP: Leg 1 still has adventures left. Rerun preascend to finish.");
    set_property(leg1PearloStage, "done");
}

void generatePreAscensionBczItems() {
    if (ploopEncounterPending()) return;
    if (!get_property("kingLiberated").to_boolean()
            && get_property("csServicesPerformed").split_string(",").count() != 11) return;

    if (!have_skill($skill[BCZ: Create Blood Thinner])) {
        item source = $item[blood cubic zirconia];
        // Mafia can count a socketed gem as available even when the codpiece is unworn.
        if (item_amount(source) == 0) {
            foreach socket in $slots[codpiece1, codpiece2, codpiece3, codpiece4, codpiece5] {
                if (equipped_item(socket) != source) continue;
                source = $item[The Eternity Codpiece];
                break;
            }
        }
        if (available_amount(source) == 0 || !is_unrestricted(source) || !can_equip(source)) return;
        catch { equip(source); }
    }

    item[skill] products = {
        $skill[BCZ: Create Blood Thinner]: $item[blood thinner],
        $skill[BCZ: Prepare Spinal Tapas]: $item[spinal tapas],
        $skill[BCZ: Craft a Pheromone Cocktail]: $item[pheromone cocktail]
    };
    foreach craft, product in products {
        int startingAmount = item_amount(product);
        while (have_skill(craft)) {
            int before = item_amount(product);
            // A rejected cast can set a Mafia error. Stop this skill and try the next one.
            string castError = catch { use_skill(1, craft); };
            if (castError != "" || item_amount(product) <= before) break;
        }
        int made = item_amount(product) - startingAmount;
        if (made > 0) print("Pre-ascension BCZ made " + made + " " + product + ".", "teal");
    }
}

void runPreAscensionPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 0) {
        return;
    }

    boolean pearlRoute = get_property(leg1PearloStage) != "";
    if (pearlRoute) {
        runLeg1PearloPreAscend();
    } else if (!halloween && my_familiar() != $familiar[Stooper] && my_inebriety() < inebriety_limit()) {
        print("Leg 1 preascend: liver has room. Running Garbo before Stooper prep.", "teal");
        garboUsage("ascend");
    }

    if (!pearlRoute && my_inebriety() == inebriety_limit() && my_familiar() != $familiar[Stooper]) {
        preCSrun(false);
    }
    if (!pearlRoute && my_inebriety() - inebriety_limit() == 1 && my_familiar() != $familiar[Stooper]) {
        use_familiar($familiar[Stooper]);
    }

    if (!needToAcquireItem($item[Drunkula's wineglass])) {
        print("Leg 1 preascend: wineglass available, drunkenness " + my_inebriety() + "/" + inebriety_limit() + ".", "teal");
        // Allow CONSUME to finish the nightcap if Stooper still has liver space after distillate.
        if (!pearlRoute && my_familiar() == $familiar[Stooper] && my_inebriety() <= inebriety_limit()) {
            string nightcapValue = halloween ? "9999" : (get_property("valueOfAdventure").to_int()/2).to_string();
            cli_execute("CONSUME ALL NIGHTCAP VALUE " + nightcapValue);
        }

        prepPvp();
        if (!pearlRoute && my_adventures() > 0) {
            if (my_inebriety() > inebriety_limit()) {
                if (halloween) {
                    cli_execute("freecandy");
                }
                garboUsage("ascend");
            } else {
                // Distillate can add adventures without putting us over Stooper's limit.
                print("Leg 1 preascend: running Garbo without a diet for " + my_adventures() + " remaining adventures.", "teal");
                garboUsage("ascend", false, true);
            }
        }

        string breakpoint = halloween ? "spookyWineglassDone" : "wineglassDone";
        if (!get_property('thoth19_event_list').contains_text(breakpoint)) {
            addBreakpoint(breakpoint);
        }
        spendPvpFightsIfNeeded();

        if (my_adventures() > 0) {
            if (halloween) {
                restoreHalloweenMPA();
            }
            abort("ERROR_PLOOP: " + my_adventures() + " adventures remain after leg 1 cleanup.");
        }
        if (!halloween) {
            prepPvp();
        }
    } else {
        print("Breakfast leg end of day, overdrunk WITHOUT wineglass", "teal");
        cli_execute("CONSUME ALL NIGHTCAP VALUE 100");
        useCombo(false);

        if (halloween) {
            if (pvp_attacks_left() == 0) collectBonusPvpFights();
            if (pvp_attacks_left() > 0) {
                prepPvp();
                spendPvpFightsIfNeeded();
            }
        } else {
            prepPvp();
        }
    }
    item maydayPackage = $item[MayDay&trade; supply package];
    int maydayCount = item_amount(maydayPackage);
    if (maydayCount > 0 && !ploopEncounterPending() && is_unrestricted(maydayPackage)) {
        catch { use(maydayCount, maydayPackage); }
        if (item_amount(maydayPackage) > 0) print("Could not open all MayDay supply packages before ascension.", "orange");
    }
    // Spend substats only after the other preascend actions are done.
    generatePreAscensionBczItems();
}

void runAscensionPhase() {
    if (get_property("ascensionsToday").to_int() == 0) {
        if (get_property(leg1PearloStage) != "" && get_property(leg1PearloStage) != "done")
            abort("ERROR_PLOOP: Leg 1 pearlo is unfinished. Resume with ploop run preascend before ascending.");
        ascendToValhalla();
    }
}

void runLoopScriptPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 1) {
        return;
    }

    print("In 2nd leg", "teal");
    breakPvpStoneEarly(false);
    beforeScriptRuns();
    if (!get_property('kingLiberated').to_boolean() && !smolReadyForPrism()) {
        if (!halloween && get_property("prusias_ploop_pathId") == "49") {
            print(florist_available());
        }
        string loopScriptClan = get_property("prusias_ploop_loopScriptClan");
        string homeClan = get_property("prusias_ploop_homeClan");
        boolean useLoopScriptClan = loopScriptClan != "";

        // Keep a path-specific clan dependency scoped to the loop script, including when
        // that script aborts, so post-run preparation and garbo resume in the home clan.
        if (useLoopScriptClan) {
            cli_execute("/whitelist " + loopScriptClan);
        }
        // UnderTheSea.ash must be called with its exact case on case-sensitive filesystems (Linux).
        // Older utsinit runs saved it as "underthesea", so correct that saved value.
        if (get_property("prusias_ploop_ascendScript") == "underthesea") {
            set_property("prusias_ploop_ascendScript", "UnderTheSea");
        }
        string errorMessage = catch {
            cli_execute(get_property("prusias_ploop_ascendScript"));
        };
        if (useLoopScriptClan) {
            cli_execute("/whitelist " + homeClan);
        }
        if (errorMessage != "") {
            abort(errorMessage);
        }
    }
}

void finishSmolRun(boolean halloween) {
    if (get_property('kingLiberated').to_boolean() || !smolReadyForPrism()) {
        return;
    }

    if (halloween) {
        if (available_amount($item[10058]) > 0) {
            int numToSauge = min(23,item_amount($item[magical sausage casing]));
            cli_execute("make " + numToSauge + " magical sausage");
            cli_execute("eat " + numToSauge + " magical sausage");
        }
        if (available_amount($item[10929]) > 0 && available_amount($item[astral pilsner]) >= 5) {
            cli_execute("cast ode to booze");
            cli_execute("drink astral pilsner");
        }
    } else if (available_amount($item[10929]) > 0 && available_amount($item[astral pilsner]) >= 5) {
        cli_execute("cast ode to booze");
        if (my_inebriety() < inebriety_limit()) {
            print("WARNING_PLOOP: Somehow empty liver after smol done??", "red");
            cli_execute("drink astral pilsner");
        }
        if (my_inebriety() == inebriety_limit()) {
            overdrink(1, $item[astral pilsner]);
        }
    }

    if (!get_property('kingLiberated').to_boolean()) {
        visit_url("place.php?whichplace=nstower&action=ns_11_prism");
    }
    cli_execute("hagnk all");
    postAscendScriptCleanup();
    cli_execute("refresh all");

    if (!halloween && my_fullness() > fullness_limit()) {
        use($item[spice melange]);
        use($item[distention pill]);
        use($item[cuppa voraci tea]);
    }
    if (available_amount($item[10929]) > 0 && my_inebriety() > inebriety_limit()) {
        while (get_property("_sweatOutSomeBoozeUsed").to_int() < 3) {
            equip($item[designer sweatpants]);
            use_skill(1, $skill[Sweat Out Some Booze]);
        }
        if (halloween) {
            cli_execute("use cuppa Sobrie tea");
            cli_execute("use synthetic dog hair pill");
        } else {
            if (my_inebriety() > inebriety_limit()) {
                cli_execute("use synthetic dog hair pill");
            }
            if (my_inebriety() > inebriety_limit()) {
                use($item[cuppa Sobrie tea]);
            }
            if (my_inebriety() > inebriety_limit()) {
                print("ERROR_PLOOP: Smol organ clearing failed. Please ping Prusais in ASS discord", "red");
            }
        }
    }
}

// Leg 2 setup and Garbo.

void prepareAndEatLegendFood(item food, string eatenProperty) {
    // These meals precede ploopgoals and Garbo, which can remove capacity gear.
    int stomachRoom = fullness_limit() - equippedOrganCapacity("Stomach Capacity") - my_fullness();
    if (get_property(eatenProperty).to_boolean() || stomachRoom < food.fullness) return;

    makeLegendFoodIfNeeded(food);
    if (available_amount(food) == 0) return;

    item milk = $item[milk of magnesium];
    if (!get_property("_milkOfMagnesiumUsed").to_boolean()
            && !get_property("milkOfMagnesiumActive").to_boolean() && is_unrestricted(milk)) {
        int milkPriceLimit = 5 * get_property("valueOfAdventure").to_int();
        if (available_amount(milk) == 0 && milkPriceLimit > 0 && can_interact()
                && get_property("autoSatisfyWithMall").to_boolean()) {
            buy(1, milk, milkPriceLimit);
        }
        if (available_amount(milk) > 0 && !use(1, milk)) {
            print("Could not use milk of magnesium before the post-UTS food.", "orange");
        }
    }
    print("Eating the " + food + " for post-UTS adventures.", "teal");
    // Mafia checks the mall when deciding whether to ask about missing milk.
    boolean milkHandled = get_property("_milkOfMagnesiumUsed").to_boolean()
        || get_property("milkOfMagnesiumActive").to_boolean();
    if (!(milkHandled ? eat(1, food) : eatsilent(1, food)))
        abort("ERROR_PLOOP: Could not eat the post-UTS " + food + ".");
}

void prepareUtsAftercoreTurns() {
    if (!isUtsAftercore()) return;

    // Pull the prepared food and ingredients before steel-organ acquisition
    // or any other post-run task needs turns.
    if (!cli_execute("hagnk all")) abort("ERROR_PLOOP: Could not empty storage after UTS.");
    if (!cli_execute("refresh all")) abort("ERROR_PLOOP: Could not refresh after the UTS storage pull.");
    prepareAndEatLegendFood($item[Calzone of Legend], "calzoneOfLegendEaten");
    prepareAndEatLegendFood($item[Pizza of Legend], "pizzaOfLegendEaten");
}

void acquireSteelOrganIfNeeded() {
    if (!get_property("prusias_ploop_alwaysSteelOrgan").to_boolean()
            && !(steel_organ_paths contains get_property("prusias_ploop_pathId"))) {
        return;
    }
    // Older versions set the tracker before running the goal, even if it stopped
    // without enough adventures. The actual skill is authoritative on retries.
    if (have_skill($skill[Liver of Steel])) {
        set_property("_prusias_ploop_got_steel_organ", "true");
        return;
    }
    if (get_property("prusias_ploop_pathId") == "55" && needsStomachOrSpleenGear())
        abort("ERROR_PLOOP: Steel-organ outfits can remove capacity gear. Clear the excess fullness or spleen before rerunning postscriptprep.");
    set_property("_prusias_ploop_got_steel_organ", "false");

    cli_execute("hagnk all");
    cli_execute("refresh all");
    cli_execute("uneffect beaten up");
    print("Trying to get steel organ");
    if (my_adventures() < 15) {
        if (item_amount($item[astral six-pack]) > 0) {
            cli_execute("use astral six-pack");
        }
        if (item_amount($item[astral pilsner]) > 0) {
            cli_execute("cast ode to booze");
            cli_execute("drink astral pilsner");
        }
    }
    //Storage is already emptied. Give the steel organ script fuel for its bumper banish.
    prefuelAsdonWithBigPies();
    if (!cli_execute("ploopgoals goal organ") || !have_skill($skill[Liver of Steel])) {
        abort("ERROR_PLOOP: Steel-organ acquisition is unfinished. Restore adventures or resolve the reported failure, then rerun ploop run postscriptprep.");
    }
    set_property("_prusias_ploop_got_steel_organ", "true");
}

void tunePostRunMoonIfNeeded() {
    if (get_property('moonTuned').to_boolean() || get_property("prusias_ploop_postRunMoonTune") == "") {
        return;
    }

    cli_execute('unequip hewn moon-rune spoon');
    if (item_amount($item[hewn moon-rune spoon]) > 0) {
        int postrunTuneMoon = get_property("prusias_ploop_postRunMoonTune").to_int();
        visit_url('inv_use.php?whichitem=10254&doit=96&whichsign='+postrunTuneMoon);
    }
}

void installPostLoopWorkshedIfNeeded() {
    if (!get_property("_workshedItemUsed").to_boolean()
            && get_property("prusias_ploop_workshedItemAfterLoopScript") != ""
            && get_workshed() == $item[none]) {
        cli_execute("use " + get_property("prusias_ploop_workshedItemAfterLoopScript"));
    }
}

boolean hasUtsPearloArg(string args, string key) {
    return create_matcher("(^|\\s)!?" + key + "(\\s|=|$)", args.to_lower_case()).find();
}

boolean leg2PearloEnabled() {
    return isUtsAftercore() && !get_property("uts_postLoopFarmPearls").to_boolean()
        && git_exists("xn-pearlo-release");
}

string leg2PearloCommand(boolean preserveSlots) {
    string args = replace_all(create_matcher("^ | $",
        replace_all(create_matcher("\\s+", get_property("uts_pearloArgs")), " ")), "");
    if (preserveSlots) {
        matcher gearFlag = create_matcher("(\"[^\"]*\"|'[^']*')|(?<!\\S)!?(?i:overcapped)(?:=\\S*)?(?:\\s+|$)", args);
        args = replace_all(create_matcher("^ | $", replace_all(gearFlag, "$1")), "");
        args += (args == "" ? "" : " ") + "!overcapped";
    }
    string command = args == "" ? "pearlo" : "pearlo " + args;
    if (get_property("valueOfAdventure").to_int() <= 0 && get_property("pearlo_voa") == "" && !hasUtsPearloArg(args, "voa"))
        command += " voa=4000";
    if (get_property("uts_postLoopCloverFishy").to_boolean() && !hasUtsPearloArg(args, "luckyfishy"))
        command += " luckyfishy";
    return command;
}

void farmUtsLeg2Pearls(boolean halloween) {
    if (!isUtsAftercore() || get_property("_prusias_ploop_leg2PearloDone").to_boolean()) return;
    if (get_property("uts_postLoopFarmPearls").to_boolean()) {
        print("UTS is configured to run Pearlo. Set uts_postLoopFarmPearls=false to use pLoop's Leg 2 pass.", "orange");
        return;
    }
    if (!git_exists("xn-pearlo-release")) {
        print("pLoop Leg 2 pearlo skipped. Install pearlo with: git checkout xn/pearlo release", "orange");
        return;
    }
    // Storage is already empty. Decide from actual equippable gear in aftercore.
    if (!halloween && bringWineglassToInventory()) {
        print("Drunkula's wineglass is available. Saving Leg 2 Pearlo for nightcap.", "teal");
        return;
    }
    if (my_adventures() <= 0) {
        print("pLoop Leg 2 pearlo skipped because no adventures remain after the steel organ.", "orange");
        return;
    }
    print("Running Leg 2 pearlo after the steel organ.", "teal");
    if (!cli_execute(leg2PearloCommand(false)))
        abort("ERROR_PLOOP: Leg 2 pearlo stopped. Resolve the error and rerun ploop run postscriptprep.");
    set_property("_prusias_ploop_leg2PearloDone", "true");
}

void runPostScriptPrepPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 1) {
        return;
    }

    finishSmolRun(halloween);
    if (!get_property('kingLiberated').to_boolean()) {
        visit_url("place.php?whichplace=nstower&action=ns_11_prism");
    }
    prepareUtsAftercoreTurns();
    // Leg 2 can open PvP in Ronin before a golem can be bought.
    if (get_property("prusias_ploop_alwaysPvP").to_boolean()
            && !get_property("prusias_ploop_neverPvpOverride").to_boolean()
            && hippy_stone_broken() && can_interact()) installMeatGolemForEarlyPvp();
    acquireSteelOrganIfNeeded();
    if (get_property("prusias_ploop_openKnobTreasury").to_boolean() && !knobOpen()) {
        openKnobTreasury();
    }
    tunePostRunMoonIfNeeded();
    returnClanStashItems();
    installPostLoopWorkshedIfNeeded();
    farmUtsLeg2Pearls(halloween);
}

void prepareLeg2Garbo() {
    shrugAT();
    cli_execute("hagnk all");
    cli_execute("refresh all");
    //ensure beach access
    if (!(available_amount($item[134]) > 0 || available_amount($item[4770]) > 0 || available_amount($item[4769]) > 0 || available_amount($item[6775]) > 0)) {
        retrieve_item(1,$item[bitchin' meatcar]);
    }
    // Rerun Mafia breakfast after pulling items from storage and opening beach access.
    runPloopBreakfast(true);

    if (my_mp() < 250 && item_amount($item[10058]) > 0 && get_property("prusias_ploop_pathId").to_int() != 49
        && (item_amount($item[magical sausage]) > 0 || item_amount($item[magical sausage casing]) > 0))
        cli_execute("eat magical sausage");
    dmt_dupe();
    //rain-doh
    if (item_amount($item[can of Rain-Doh]) > 0) {
        cli_execute("use can of Rain-Doh");
    }
    unequipFamiliarItem($familiar[Left-Hand Man]);
    

    //Cover paths that skip the steel organ or run leg 2 directly. The shared
    //prefuel ledger remembers any fuel supplied before the organ quest.
    prefuelAsdonWithBigPies();
    if (available_amount($item[5553]) > 0) {
        //rain-doh
        cli_execute("use can of rain-doh");
    }

    //shrug all AT songs that are not limited
    cli_execute('shrug stevedave');
}

int freePearloFishy() {
    int turns = have_effect($effect[Fishy]);
    if (get_property("skateParkStatus") == "ice" && !get_property("_skateBuff1").to_boolean()) turns += 30;
    if (available_amount($item[fishy pipe]) > 0 && !get_property("_fishyPipeUsed").to_boolean()) turns += 10;
    return turns;
}

string overflowPearloArgs() {
    // Price overflow against ordinary turn burning, with the same 4k default as
    // postscriptprep. Cover it with free Fishy so refresh trips cannot eat the budget.
    int voa = get_property("valueOfAdventure").to_int();
    if (voa <= 0) voa = 4000;
    return " overcapped !force !strand !luckyfishy !leeroyjenkins voa=" + min(4000, voa);
}

int[string] leg2OverflowPearloEstimates() {
    string report;
    string errorMessage = catch {
        report = cli_execute_output("pearlo profit drunk" + overflowPearloArgs());
    };
    if (errorMessage != "") print("Leg 2 overflow Pearlo estimate stopped: " + errorMessage, "orange");
    return profitablePearloZoneTurns(report);
}

boolean garboUsesCowo() {
    return create_matcher("(?i)(^|\\s)farmingmethod[=\\s]+(cowo|\"cowo\"|'cowo')(\\s|$)",
        get_property("prusias_ploop_garboAdditionalArg")).find();
}

boolean shouldSaveLeg2PearloFishy() {
    if (!leg2PearloEnabled() || freePearloFishy() <= have_effect($effect[Fishy])) return false;
    // Leave Fishy available for Garbo's explicitly selected underwater farming.
    string args = get_property("prusias_ploop_garboAdditionalArg").to_lower_case();
    if (garboUsesCowo() || create_matcher("(^|\\s)yachtzeechain(\\s|$)", args).find()
            || can_adventure($location[The Sunken Party Yacht])
            || get_property("prusias_ploop_yachtzeeOption").to_boolean()) return false;
    return bringWineglassToInventory() && leg2OverflowPearloEstimates().count() > 0;
}

void runLeg2GarboPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 1) {
        return;
    }

    breakPvpStoneEarly(false);
    boolean kingLiberated = get_property("kingLiberated").to_boolean();
    int borrowedTimeMaxPrice = get_property("prusias_ploop_leg2BorrowedTimeMaxPrice").to_int();
    item borrowedTime = $item[borrowed time];
    if (kingLiberated && borrowedTimeMaxPrice > 0 && !get_property("_borrowedTimeUsed").to_boolean()
            && my_inebriety() <= inebriety_limit() && !needsStomachOrSpleenGear()
            && is_unrestricted(borrowedTime)) {
        if (available_amount(borrowedTime) == 0 && can_interact()) {
            if (storage_amount(borrowedTime) > 0) take_storage(1, borrowedTime);
            else buy(1, borrowedTime, borrowedTimeMaxPrice);
        }
        if (available_amount(borrowedTime) > 0) {
            print("Using borrowed time for Leg 2 Garbo.", "teal");
            if (!use(1, borrowedTime)) print("Could not use borrowed time. Continuing Leg 2.", "orange");
        }
    }

    boolean needsGarbo = kingLiberated
        && (my_inebriety() < inebriety_limit()
            || my_fullness() < fullness_limit()
            || my_spleen_use() < spleen_limit()
            || (my_adventures() > 0 && my_inebriety() <= inebriety_limit()));
    if (needsGarbo) {
        if (needsStomachOrSpleenGear())
            abort("ERROR_PLOOP: Garbo removes organ capacity gear. Clear excess fullness or spleen before running leg2garbo. Use expanded organs after Garbo.");
        if (halloween) cli_execute("CONSUME ALL VALUE 10000");
        else runPloopBreakfast(false);
        prepareLeg2Garbo();

        string args = halloween ? "nobarf" : "";
        string workshed = get_property("prusias_ploop_garboPostAscendWorkshed");
        if (workshed != "") args = `workshed="` + workshed + `" ` + args;
        if (!halloween && shouldSaveLeg2PearloFishy()) {
            print("Saving the fishy pipe and Lutz for Leg 2 Pearlo after Garbo.", "teal");
            runGarboSavingPearloFishy(args, "");
        } else {
            garboUsage(args);
        }
        if (halloween) cli_execute("freecandy");
    }
    runPloopBreakfast(false);
}

// Leg 2 nightcap and rollover.

void equipLeftHandManForNightcap() {
    use_familiar($familiar[Left-Hand Man]);
    equip($slot[familiar], $item[none]);
    if (item_amount($item[8437]) > 0) //green
        equip($slot[familiar], $item[8437]);
    if (item_amount($item[8435]) > 0) //red
        equip($slot[familiar], $item[8435]);
    if (item_amount($item[8436]) > 0) //blue
        equip($slot[familiar], $item[8436]);
}

void nightcapFamiliar() {
    if (!get_property("prusias_ploop_disableOffhandRemarkable").to_boolean() 
            && have_skill($skill[7464]) && !get_property("_aug13Cast").to_boolean() && get_property("_augSkillsCast").to_int() < 5) {
        use_skill($skill[7464]);
    }
    if (have_effect($effect[Offhand Remarkable]) > 0
            && have_familiar($familiar[Left-Hand Man])) {
        equipLeftHandManForNightcap();
    } else if (have_familiar($familiar[Trick-or-Treating Tot])) {
        use_familiar($familiar[Trick-or-Treating Tot]);
        equip( $slot[familiar], $item[none]);
        cli_execute("acquire li'l unicorn costume");
        equip( $slot[familiar], $item[li'l unicorn costume]);
    } else if (have_familiar($familiar[Left-Hand Man])) {
        equipLeftHandManForNightcap();
    } else if (item_amount($item[solid shifting time weirdness]) > 0) {
        equip($slot[familiar], $item[solid shifting time weirdness]);
    }
}

void equipNightcapOutfit() {
    foreach key,piece in outfit_pieces(get_property("prusias_ploop_nightcapOutfit")) {
        if (piece == $item[stinky cheese diaper] && available_amount($item[stinky cheese diaper]) == 0) {
            cli_execute("fold stinky cheese diaper");
        } else if (piece == $item[loathing legion knife] && available_amount($item[loathing legion knife]) == 0) {
            cli_execute("fold loathing legion knife");
        }
    }
    string outfitName = get_property("prusias_ploop_nightcapOutfit");
    if (outfitName != "" && !cli_execute("outfit " + outfitName))
        abort("ERROR_PLOOP: Could not equip the rollover outfit " + outfitName + ".");
    if (available_amount($item[burning cape]) > 0)
        cli_execute("equip burning cape");
}

// Split diet: liver -> pearlsBeforeFill -> fill -> dress.
// Full diet: drink -> dress. Both finish with overflow -> final (hook started).
string leg2NightcapStage = "_prusias_ploop_leg2OverflowPending";
string leg2RolloverOutfit = "_prusias_ploop_leg2RolloverOutfit";

void checkpointRolloverOutfit() {
    buffer saved;
    saved.append(my_familiar().to_int() + "," + equipped_item($slot[familiar]).to_int());
    foreach place, piece in saveEquippedGear()
        saved.append(";" + place + "," + piece.to_int());
    set_property(leg2RolloverOutfit, saved.to_string());
}

void restoreRolloverOutfitCheckpoint() {
    string saved = get_property(leg2RolloverOutfit);
    if (saved == "") return;
    string[int] entries = saved.split_string(";");
    string[int] familiarEntry = entries[0].split_string(",");
    familiar rolloverFamiliar = familiarEntry[0].to_int().to_familiar();
    item familiarItem = familiarEntry[1].to_int().to_item();
    item[slot] gear;
    for index from 1 to count(entries) - 1 {
        string[int] entry = entries[index].split_string(",");
        gear[entry[0].to_slot()] = entry[1].to_int().to_item();
    }
    if (my_familiar() != rolloverFamiliar && !use_familiar(rolloverFamiliar))
        abort("ERROR_PLOOP: Could not restore the rollover familiar.");
    restoreEquippedGear(gear);
    if (equipped_item($slot[familiar]) != familiarItem && !equip($slot[familiar], familiarItem))
        abort("ERROR_PLOOP: Could not restore the rollover familiar equipment.");
}

int nightcapMPA() {
    string mpa = get_property("prusias_ploop_nightcapMPA");
    if (mpa == "" || mpa.to_lower_case() == "false") mpa = get_property("valueOfAdventure");
    return mpa.to_int();
}

void prepareNightcap(boolean splitDiet) {
    // Install a maid when the campground lacks one.
    int profitOffset = 100;
    visit_url("campground.php?action=inspectdwelling");
    int[item] campground = get_campground();
    if (campground[$item[Clockwork Maid]] == 0 && campground[$item[Meat Butler]] == 0
            && campground[$item[Meat Maid]] == 0 && campground[$item[portable housekeeping robot]] == 0) {
        if (available_amount($item[Clockwork Maid]) > 0 || buy(1, $item[Clockwork Maid], (8 * get_property("valueOfAdventure").to_int()) - profitOffset) == 1) {
            use(1, $item[Clockwork Maid]);
            print("Installed Clockwork Maid", "green");
        } else if (available_amount($item[Meat Butler]) > 0 || buy(1, $item[Meat Butler], (4 * get_property("valueOfAdventure").to_int()) - profitOffset) == 1) {
            use(1, $item[Meat Butler]);
            print("Installed Meat Butler", "lime");
        } else if (available_amount($item[Meat Maid]) > 0 || buy(1, $item[Meat Maid], (4 * get_property("valueOfAdventure").to_int()) - profitOffset) == 1) {
            use(1, $item[Meat Maid]);
            print("Installed Meat Maid", "lime");
        } else {
            print("Clockwork Maid, Meat Butler, and Meat Maid both outside price range.", "red");
        }
    } else {
        print("We already have a Maid or Butler installed", "red");
    }
    if (have_familiar($familiar[Stooper]) && !use_familiar($familiar[Stooper]))
        abort("ERROR_PLOOP: Could not equip Stooper for nightcap prep.");
    boolean yetiNightcap = coolerYetiNightcapEligible();
    boolean yetiQueued = yetiNightcap && get_property("coolerYetiMode") == "adventures";
    if (!yetiQueued && my_inebriety() < inebriety_limit()) {
        boolean sipped = get_property("familiarSweat").to_int() >= 10
            && (available_amount($item[tiny stillsuit]) > 0 || have_equipped($item[tiny stillsuit]))
            && cli_execute("drink stillsuit distillate");
        if (!sipped && !splitDiet && !yetiNightcap)
            cli_execute("CONSUME ALL VALUE " + (get_property("valueOfAdventure").to_int()));
    }
    if (get_property("prusias_ploop_alwaysPvP").to_boolean()) {
        prepPvp();
        if (get_property("prusias_ploop_neverPvpOverride").to_boolean()) {
            print("PLOOP: PVP is disabled by user preference. Skipping pvp script", "red");
        } else {
            cli_execute("pvp_mab");
        }
        if (have_familiar($familiar[Stooper]) && !use_familiar($familiar[Stooper]))
            abort("ERROR_PLOOP: Could not restore Stooper after nightcap PvP.");
    }
    if (available_amount($item[burning cape]) > 0) {
        cli_execute("equip burning cape");
    } else if (mall_price($item[burning newspaper]) < get_property("valueOfAdventure").to_int()) {
        if (available_amount($item[burning newspaper]) == 0) {
            cli_execute("buy 1 burning newspaper @" + get_property("valueOfAdventure").to_int());
        }
        cli_execute("make burning cape");
        cli_execute("equip burning cape");
    }

    equipNightcapOutfit();
}

void farmLeg2NightcapPearls(boolean beforeFoodSpleen) {
    if (!leg2PearloEnabled() || my_adventures() <= 0
            || get_property("_prusias_ploop_leg2PearloDone").to_boolean()) return;
    if (!bringWineglassToInventory()) {
        print("Leg 2 nightcap Pearlo needs an equippable Drunkula's wineglass.", "orange");
        return;
    }

    print("Running Leg 2 Pearlo with Drunkula's wineglass "
        + (beforeFoodSpleen ? "before filling stomach and spleen." : "after the nightcap diet."), "teal");
    try {
        boolean completed = runPearloPass(leg2PearloCommand(beforeFoodSpleen), "nightcap");
        if (!completed) print("Leg 2 nightcap Pearlo stopped. Continuing nightcap.", "orange");
        // Save a finished Pearlo pass even if restoring the outfit fails.
        if (beforeFoodSpleen) set_property(leg2NightcapStage, "fill");
        else set_property("_prusias_ploop_leg2PearloDone", "true");
    } finally {
        if (!ploopEncounterPending()) restoreRolloverOutfitCheckpoint();
    }
}

void runPostDayScript() {
    string script = get_property("prusias_ploop_postDayScript");
    if (script == "") {
        return;
    }

    print("Running post day script: " + script, "teal");
    // capture the result so a failing script does not stop the day before ptrack records it
    if (!cli_execute(script)) {
        print("ERROR_PLOOP: Post day script failed: " + script, "red");
    }
}

//Tickets vanish at rollover wherever they are, so any still held were bought today.
//Takes the higher of the raffle page's count and the tickets held.
int raffleTicketsBoughtToday() {
    item ticket = $item[raffle ticket];
    int held = item_amount(ticket) + closet_amount(ticket) + storage_amount(ticket);
    matcher purchased = create_matcher("You have purchased ([\\d,]+) ticket", visit_url("raffle.php"));
    int listed = purchased.find() ? purchased.group(1).to_int() : 0;
    return max(held, listed);
}

void buyRaffleTicketsIfWanted() {
    int wanted = get_property("prusias_ploop_raffleTicketCount").to_int();
    if (wanted <= 0 || !get_property("kingLiberated").to_boolean())
        return;
    int bought = raffleTicketsBoughtToday();
    if (bought >= wanted) {
        print("Already bought " + bought + " of " + wanted + " raffle tickets today.", "teal");
        return;
    }
    int missing = wanted - bought;
    print("Buying " + missing + " raffle tickets, with " + bought + " of " + wanted + " bought today.", "teal");
    //the raffle command returns true when it cannot reach the raffle house
    int heldBefore = item_amount($item[raffle ticket]);
    if (!cli_execute("raffle " + missing + " inventory") || item_amount($item[raffle ticket]) < heldBefore + missing)
        print("ERROR_PLOOP: Could not buy " + missing + " raffle tickets.", "red");
}

int rolloverAdventureGain(int cap) {
    // Mafia already includes the daily grant, equipment, campground, and Borrowed Time.
    int gain = numeric_modifier("Adventures").to_int();
    int potentialSpend = max(0, my_adventures() + gain - cap);
    if (potentialSpend == 0) return gain;

    // Ask Mafia to model bonuses that could expire during the burn. Offhand
    // Remarkable boosts rollover equipment instead of adding turns directly.
    buffer expiring;
    foreach buff, duration in my_effects() {
        if (duration <= potentialSpend
                && (numeric_modifier(buff, "Adventures") > 0 || buff == $effect[Offhand Remarkable]))
            expiring.append("; uneffect " + buff);
    }
    if (expiring.length() == 0) return gain;
    if (!cli_execute("whatif quiet" + expiring.to_string()))
        abort("ERROR_PLOOP: Could not project rollover without expiring effects. Rerun ploop run nightcap.");
    return min(gain, numeric_modifier("Generated:_spec", "Adventures").to_int());
}

void farmLeg2OverflowPearls(int floor) {
    if (!leg2PearloEnabled() || freePearloFishy() <= 0 || !bringWineglassToInventory()) return;
    boolean[string] tried;
    while (my_adventures() > floor) {
        int[string] estimates = leg2OverflowPearloEstimates();
        string target;
        foreach zone, turns in estimates {
            if (!tried[zone] && turns <= my_adventures() - floor
                    && (target == "" || turns < estimates[target])) target = zone;
        }
        if (target == "") return;
        tried[target] = true;
        print("Leg 2 overflow: trying the " + target + " pearl with " + (my_adventures() - floor) + " spare adventures.", "teal");
        if (!cli_execute("pearlo" + overflowPearloArgs() + " pearls=" + target + " halt=" + floor)) {
            if (ploopEncounterPending() || have_effect($effect[Beaten Up]) > 0)
                abort("ERROR_PLOOP: Check the last Pearlo encounter before rerunning ploop run nightcap.");
            print("Leg 2 overflow Pearlo stopped. Spending the remaining overflow with the normal turn burn.", "orange");
            return;
        }
        if (freePearloFishy() <= 0) return;
    }
}

boolean dressForCowoOverflow(boolean overdrunk) {
    string objective = "moxie, 0.2 muscle, 0.2 weapon damage, 0.2 weapon damage percent, adventure underwater";
    if (my_familiar() != $familiar[none] && !my_familiar().underwater)
        objective += ", underwater familiar";
    boolean needsFoodSpleenGear = needsStomachOrSpleenGear();
    boolean needsLiverGear = !overdrunk && my_inebriety() > inebriety_limit() - equippedOrganCapacity("Liver Capacity");
    foreach place in $slots[hat, weapon, off-hand, back, shirt, pants, acc1, acc2, acc3] {
        item worn = equipped_item(place);
        if ((overdrunk && worn == $item[Drunkula's wineglass])
                || (needsFoodSpleenGear && (numeric_modifier(worn, "Stomach Capacity") > 0
                    || numeric_modifier(worn, "Spleen Capacity") > 0))
                || (needsLiverGear && numeric_modifier(worn, "Liver Capacity") > 0))
            objective += ", +equip " + worn;
    }
    // The rollover checkpoint needs the original item forms to still exist.
    string foldables = get_property("maximizerFoldables");
    boolean dressed;
    try {
        set_property("maximizerFoldables", "false");
        dressed = maximize(objective, false);
    } finally {
        set_property("maximizerFoldables", foldables);
    }
    return dressed;
}

boolean prepareCowoOverflowFight() {
    if (!boolean_modifier("Adventure Underwater") || (my_familiar() != $familiar[none]
            && !my_familiar().underwater && !boolean_modifier("Underwater Familiar"))) return false;
    if (my_inebriety() > inebriety_limit() && equipped_item($slot[off-hand]) != $item[Drunkula's wineglass])
        return false;
    item weapon = equipped_item($slot[weapon]);
    if (weapon == $item[none]) return false;
    boolean ranged = weapon_type(weapon) == $stat[Moxie];
    int attack = my_buffedstat(ranged ? $stat[Moxie] : $stat[Muscle]);
    int effectiveAttack = ranged ? floor(0.75 * attack) : attack;
    float weaponDamage = floor(get_power(weapon) / 10.0) + numeric_modifier("Weapon Damage")
        + (ranged ? numeric_modifier("Ranged Damage") : 0);
    float damageMultiplier = 1.0 + numeric_modifier("Weapon Damage Percent") / 100.0;
    boolean cannotMiss = boolean_modifier("Attacks Can't Miss");
    foreach mob in $monsters[sea cow, sea cowboy, Mer-kin rustler] {
        if (is_banished(mob)) continue;
        int defense = monster_defense(mob);
        int hitFloor = defense + 10 + floor(max(0, defense - 200) / 20.0);
        float damage = (max(0, effectiveAttack - defense) + weaponDamage) * damageMultiplier;
        // Leave room for fumbles and missed rounds well below the combat round cap.
        if (my_buffedstat($stat[Moxie]) < monster_attack(mob) + 10
                || (!cannotMiss && attack < hitFloor) || 5 * damage < monster_hp(mob))
            return false;
    }
    if (have_effect($effect[Fishy]) > 0) return true;
    if (!get_property("_fishyPipeUsed").to_boolean() && available_amount($item[fishy pipe]) > 0
            && !use(1, $item[fishy pipe]))
        print("Leg 2 overflow: could not use the fishy pipe.", "blue");
    if (have_effect($effect[Fishy]) == 0 && get_property("skateParkStatus") == "ice"
            && !get_property("_skateBuff1").to_boolean() && !cli_execute("skate lutz"))
        print("Leg 2 overflow: could not get Fishy from Lutz.", "blue");
    return have_effect($effect[Fishy]) > 0;
}

void burnLeg2OverflowFights(location farm, int floor, boolean overdrunk) {
    if (my_fullness() > fullness_limit() || my_spleen_use() > spleen_limit()) {
        int baselineLiver = inebriety_limit() - equippedOrganCapacity("Liver Capacity")
            - (my_familiar() == $familiar[Stooper] ? 1 : 0);
        // The two liver extenders and Stooper can add at most three.
        equipOrganExtenders(my_inebriety() <= baselineLiver + 3, true);
    }
    if (overdrunk && equipped_item($slot[off-hand]) != $item[Drunkula's wineglass]) {
        if (weapon_hands(equipped_item($slot[weapon])) > 1 && !equip($slot[weapon], $item[none]))
            abort("ERROR_PLOOP: Could not clear the weapon slot for Drunkula's wineglass.");
        if (!equip($slot[off-hand], $item[Drunkula's wineglass]))
            abort("ERROR_PLOOP: Could not equip Drunkula's wineglass for Leg 2 overflow.");
    }
    if (equipped_item($slot[weapon]) == $item[none] && can_equip($item[June cleaver])
            && item_amount($item[June cleaver]) > 0)
        equip($slot[weapon], $item[June cleaver]);
    boolean cowo = farm == $location[The Coral Corral];
    if (cowo && (!dressForCowoOverflow(overdrunk) || !prepareCowoOverflowFight())) return;
    print("Leg 2 overflow: spending up to " + (my_adventures() - floor) + " adventures at " + farm + ".", "teal");
    int freeEncounters = 0;
    // Between-battle checks run after the Fishy check. Budget a two-turn
    // dive even with Fishy in case the effect is lost before the request.
    int diveBuffer = cowo ? 1 : 0;
    while (my_adventures() > floor + diveBuffer) {
        if (cowo && !prepareCowoOverflowFight()) return;
        if (attackAt(farm)) freeEncounters = 0;
        else if (++freeEncounters >= 3)
            abort("ERROR_PLOOP: Three consecutive encounters at " + farm + " spent no adventures. Check the last encounter before rerunning nightcap.");
    }
}

void burnLeg2Overflow(int floor) {
    if (my_adventures() <= floor) return;
    if (ploopEncounterPending()) abort("ERROR_PLOOP: Finish the current encounter before burning Leg 2 overflow.");

    location barf = $location[Barf Mountain];
    location corral = $location[The Coral Corral];
    location warren = $location[The Dire Warren];
    boolean overdrunk = my_inebriety() > inebriety_limit();
    boolean canFight = !overdrunk || bringWineglassToInventory();
    if (canFight && can_adventure(barf)) {
        burnLeg2OverflowFights(barf, floor, overdrunk);
        return;
    }
    // The wineglass attack macro cannot tame a wild seahorse.
    if (my_adventures() - floor >= 2 && canFight && garboUsesCowo() && get_property("seahorseName") != ""
            && can_adventure(corral) && freePearloFishy() > 0) {
        location previousLocation = my_location();
        set_location(corral);
        burnLeg2OverflowFights(corral, floor, overdrunk);
        if (my_adventures() <= floor) return;
        set_location(previousLocation);
        if (my_adventures() > floor + 1)
            print("Leg 2 overflow: Coral Corral setup is unavailable for the remaining turns.", "blue");
        restoreRolloverOutfitCheckpoint();
    }
    if (available_amount($item[Beach Comb]) > 0 || available_amount($item[driftwood beach comb]) > 0) {
        int turns = my_adventures() - floor;
        print("Leg 2 overflow: combing for up to " + turns + " paid adventures.", "teal");
        string comboError = catch {
            useCombo(turns, true);
        };
        if (ploopEncounterPending())
            abort("ERROR_PLOOP: Finish the beach choice before rerunning ploop run nightcap.");
        if (comboError != "") print("Leg 2 overflow: Combo stopped: " + comboError, "orange");
    }
    if (my_adventures() > floor && canFight && can_adventure(warren))
        burnLeg2OverflowFights(warren, floor, overdrunk);
}

void spendLeg2RolloverOverflow() {
    if (ploopEncounterPending()) abort("ERROR_PLOOP: Finish the current encounter before resuming nightcap.");
    if (have_effect($effect[A Date With Tomorrow]) > 0) {
        print("Skipping Leg 2 overflow spending to keep A Date With Tomorrow for rollover.", "teal");
        return;
    }
    // Load campground furnishings before refreshing Mafia's cached modifiers.
    visit_url("campground.php");
    visit_url("campground.php?action=inspectdwelling");
    if (!refresh_status()) abort("ERROR_PLOOP: Could not refresh the rollover projection. Rerun ploop run nightcap.");
    int cap = 200;
    int projected = my_adventures() + rolloverAdventureGain(cap);
    int overflow = min(my_adventures(), max(0, projected - cap));
    if (overflow == 0) return;

    int floor = my_adventures() - overflow;
    print("Leg 2 rollover projects " + projected + " adventures. Keeping " + floor + " and spending up to " + overflow + ".", "teal");
    checkpointRolloverOutfit();
    try {
        farmLeg2OverflowPearls(floor);
        burnLeg2Overflow(floor);
    } finally {
        // Keep the checkpoint for a retry if an open encounter prevents changing gear.
        if (!ploopEncounterPending()) restoreRolloverOutfitCheckpoint();
    }
    if (ploopEncounterPending()) abort("ERROR_PLOOP: Finish the current encounter before resuming nightcap.");
    if (my_adventures() > floor)
        abort("ERROR_PLOOP: " + (my_adventures() - floor)
            + " overflow adventures remain. Check the turn burn or spend the excess, then rerun ploop run nightcap.");
    if (my_adventures() < floor)
        abort("ERROR_PLOOP: The turn burn spent " + (floor - my_adventures()) + " adventures below the rollover target.");
}

void runNightcapPhase(boolean halloween) {
    if (get_property("ascensionsToday").to_int() != 1) {
        return;
    }

    boolean kingLiberated = get_property("kingLiberated").to_boolean();
    boolean trackNightcap = kingLiberated && !halloween;
    if (trackNightcap) {
        string stage = get_property(leg2NightcapStage);
        if (stage == "" || stage == "false") {
            boolean readyLiver = my_inebriety() == inebriety_limit()
                || (my_inebriety() < inebriety_limit() && coolerYetiNightcapEligible());
            if (readyLiver && my_adventures() == 0) stage = "prepare";
        } else {
            if (ploopEncounterPending()) abort("ERROR_PLOOP: Finish the current encounter before resuming nightcap.");
            restoreRolloverOutfitCheckpoint();
        }

        switch (stage) {
            case "prepare":
                set_property(leg2NightcapStage, "prepare");
                boolean splitDiet = leg2PearloEnabled() && !get_property("_prusias_ploop_leg2PearloDone").to_boolean()
                    && !needsStomachOrSpleenGear() && bringWineglassToInventory();
                prepareNightcap(splitDiet);
                checkpointRolloverOutfit();
                consumeNightcapDiet(leg2NightcapStage, splitDiet ? "liver" : "drink",
                    splitDiet ? "pearlsBeforeFill" : "dress", nightcapMPA(), false);
                break;
            case "liver":
            case "drink":
                consumeNightcapDiet(leg2NightcapStage, stage,
                    stage == "liver" ? "pearlsBeforeFill" : "dress", nightcapMPA(), true);
                break;
            case "true":
                // A pending burn saved by an older version only has the configured outfit.
                equipNightcapOutfit();
                break;
            case "":
            case "false":
            case "pearlsBeforeFill":
            case "fill":
            case "dress":
            case "overflow":
            case "final": break;
            default: abort("ERROR_PLOOP: Unknown Leg 2 nightcap checkpoint: " + stage);
        }

        string dietStage = get_property(leg2NightcapStage);
        if (dietStage == "pearlsBeforeFill") {
            farmLeg2NightcapPearls(true);
            set_property(leg2NightcapStage, "fill");
            dietStage = "fill";
        }
        if (dietStage == "fill") {
            try {
                equipOrganExtenders(false, true);
                consumeFoodSpleenDiet(nightcapMPA(), "nightcap");
                set_property(leg2NightcapStage, "dress");
            } finally {
                restoreRolloverOutfitCheckpoint();
            }
        }

        boolean readyToDress = get_property(leg2NightcapStage) == "dress";
        if (readyToDress || stage == "true") {
            if (readyToDress) farmLeg2NightcapPearls(false);
            nightcapFamiliar();
            checkpointRolloverOutfit();
            set_property(leg2NightcapStage, "overflow");
        }
    } else if (halloween && kingLiberated && my_inebriety() == inebriety_limit() && my_adventures() < 5) {
        prepareNightcap(false);
        consumeNightcapDiet("", "", "", nightcapMPA(), false);
        nightcapFamiliar();
        print("Consider using wineglass to burn the rest of your turns for halloween!", "red");
    }

    buyRaffleTicketsIfWanted();

    string breakpoint = halloween ? "halloweenEnd" : "end";
    boolean needsBreakpoint = !get_property('thoth19_event_list').contains_text(breakpoint);
    string stage = trackNightcap ? get_property(leg2NightcapStage) : "";
    if (stage == "overflow") {
        // Run the hook before measuring the burn budget. It can change the
        // rollover outfit, campground, or held turns. Avoid replaying it on retry.
        set_property(leg2RolloverOutfit, "");
        set_property(leg2NightcapStage, "final");
    }
    if (needsBreakpoint && stage != "final") runPostDayScript();

    boolean finishingLeg2 = trackNightcap && get_property(leg2NightcapStage) == "final";
    if (finishingLeg2) spendLeg2RolloverOverflow();
    if (needsBreakpoint) {
        addBreakpoint(breakpoint);
        cli_execute("ptrack recap");
    }
    if (finishingLeg2) {
        set_property(leg2NightcapStage, "");
        set_property(leg2RolloverOutfit, "");
    }
    if (halloween) {
        restoreHalloweenMPA();
    }
}

void executePloopChunk(string chunk, boolean halloween) {
    restoreLeg1PearloFishy();
    switch (chunk) {
        case "breakfast": runBreakfastPhase(halloween); break;
        case "leg1garbo": runLeg1GarboPhase(halloween); break;
        case "preascend": runPreAscensionPhase(halloween); break;
        case "ascend": runAscensionPhase(); break;
        case "loopscript": runLoopScriptPhase(halloween); break;
        case "postscriptprep": runPostScriptPrepPhase(halloween); break;
        case "leg2garbo": runLeg2GarboPhase(halloween); break;
        case "nightcap": runNightcapPhase(halloween); break;
    }
}

void reentrantWrapper() {
    boolean halloween = isHalloween();
    cli_execute("/whitelist " + get_property("prusias_ploop_homeClan"));
    if (halloween) {
        enableHalloweenMode();
    }

    foreach index, chunk in PLOOP_CHUNKS {
        executePloopChunk(chunk.name, halloween);
    }

    if (!halloween) {
        print("Plooping Complete!", "teal");
        print_html("<i>You just plooped yourself</i>");
        cli_execute("pUpdates check ploop");
    }
}

void runPloopChunk(string chunk) {
    boolean halloween = isHalloween();
    cli_execute("/whitelist " + get_property("prusias_ploop_homeClan"));
    if (halloween) {
        enableHalloweenMode();
    }

    executePloopChunk(chunk, halloween);

    if (halloween) {
        restoreHalloweenMPA();
    }
}

void runNextPloopChunk() {
    resetRunNextTrackerIfNeeded();

    string completedChunk = get_property("prusias_ploop_runNextCompletedChunk");
    int nextIndex = 0;
    if (completedChunk != "") {
        int completedIndex = getPloopChunkIndex(completedChunk);
        if (completedIndex < 0) {
            print("ERROR_PLOOP: Invalid run next tracker value: " + completedChunk, "red");
            print("Clear prusias_ploop_runNextCompletedChunk before running again.", "red");
            return;
        }
        nextIndex = completedIndex + 1;
    }

    if (nextIndex >= PLOOP_CHUNKS.count()) {
        print("All pLoop chunks have been completed by run next today.", "teal");
        return;
    }

    string nextChunk = PLOOP_CHUNKS[nextIndex].name;
    print("Running next pLoop chunk: " + nextChunk, "teal");
    runPloopChunk(nextChunk);
    set_property("prusias_ploop_runNextCompletedChunk", nextChunk);
    print("Completed pLoop chunk: " + nextChunk, "teal");
}

void clearAcquisitionList() {
    set_property("prusias_ploop_preAscendAcquireList","");
    print("Acquisition List emptied. No additional items outside those specified in README will be acquired before ascension.");
}

void clearClanStashAcquireList() {
    set_property("prusias_ploop_preAscendClanStashAcquireList", "");
    print("Clan stash acquisition list emptied. No items will be attempted to be pulled from clan stash before ascension.");
}

void addAcquisitionListItem(string itemToAdd) {
    item it = itemToAdd.to_item();
    if (it == $item[none]) {
        print("Not a valid item. Double check spelling", "red");
    } else {
        appendItemToProperty(it, "prusias_ploop_preAscendAcquireList");
    }
}

void addClanStashAcquireItem(string itemToAdd) {
    item it = itemToAdd.to_item();
    if (it == $item[none]) {
        print("Not a valid item. Double check spelling", "red");
    } else {
        appendItemToProperty(it, "prusias_ploop_preAscendClanStashAcquireList");
    }
}

void main(string input) {
    // Keep reports read-only, before the usual Halloween and PvP setup.
    string reportInput = replace_all(create_matcher("^\\s+|\\s+$", input), "").to_lower_case();
    if (reportInput == "listinitargs") {
        listInitArgs();
        return;
    }
    if (create_matcher("^run\\s+help$", reportInput).find()) {
        printPloopChunkHelp();
        return;
    }
    restoreHalloweenMPA();

    string [int] commands = input.split_string("\\s+");
    for(int i = 0; i < commands.count(); ++i){
        switch(commands[i].to_lower_case()){
            case "fullday":
                if (get_property("prusias_ploop_ascendScript") == "") {
                    ploopHelper();
                    return;
                }
                reentrantWrapper();
                restoreHalloweenMPA();
                return;
            case "run":
                if (i + 1 >= commands.count()) {
                    printPloopChunkHelp();
                    return;
                }
                i = i + 1;
                string phase = commands[i].to_lower_case();
                if (phase == "next") {
                    runNextPloopChunk();
                    return;
                }
                if (!isPloopChunk(phase)) {
                    print("Unknown pLoop phase: " + phase, "red");
                    return;
                }
                runPloopChunk(phase);
                return;
            case "init":
                init();
                return;
            case "csinit":
                csInit();
                return;
            case "smolinit":
                smolInit();
                return;
            case "utsinit":
                utsInit();
                return;
            case "roboinit":
                robotInit();
                return;
            case "clearacquirelist":
                clearAcquisitionList();
                return;
            case "addacquirelist":
                if(i + 1 < commands.count())
                {
                    i = i+1;
                    string blacklistInput = "";
                    while (i < commands.count()) {
                        blacklistInput += commands[i] + " ";
                        i++;
                    }
                    addAcquisitionListItem(blacklistInput);
                } else {
                    print("Please provide an item name as an argument.", "red");
                }
                return;
            case "clearclanstashlist":
                clearClanStashAcquireList();
                return;
            case "addclanstashlist":
                if(i + 1 < commands.count())
                {
                    i = i+1;
                    string clanStashInput = "";
                    while (i < commands.count()) {
                        clanStashInput += commands[i] + " ";
                        i++;
                    }
                    print(clanStashInput);
                    addClanStashAcquireItem(clanStashInput);
                } else {
                    print("Please provide an item name as an argument.", "red");
                }
                return;
            case "save":
                if(i + 1 < commands.count()) {
                    i = i+1;
                    string saveName = commands[i];
                    saveAllProperties(saveName);
                } else {
                    print("Please provide a save name as an argument.", "red");
                }
                return;
            case "load":
                if(i + 1 < commands.count()) {
                    i = i+1;
                    string saveName = commands[i];
                    loadAllProperties(saveName);
                } else {
                    print("Please provide a save name as an argument.", "red");
                }
                return;
            case "listsaves":
                listSaves();
                return;
            case "knob":
                openKnobTreasury();
                return;
            case "options":
            case "option":
                optional_help_info();
                return;
            default:
                ploopHelper();
                return;
        }
    }
}
