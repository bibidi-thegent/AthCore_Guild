-- Data/DungeonTeleports.lua
-- M+ dungeon teleport spell data organized by expansion and season.
-- Seasons listed most recent first within each expansion.
-- spellName is the actual castable spell name (as used in /cast macros).

local A = AthGuild

A.TeleportExpansions = {
    -- ═══════════════════════════════════════════════════════════════════════════
    -- MIDNIGHT
    -- ═══════════════════════════════════════════════════════════════════════════
    {
        key   = "midnight",
        label = "Midnight",
        seasons = {
            {
                label = "Season 1",
                dungeons = {
                    { name = "Windrunner Spire",        spellID = 1254400, spellName = "Path of the Windrunners"      },
                    { name = "Magisters' Terrace",      spellID = 1254572, spellName = "Path of Devoted Magistry"     },
                    { name = "Nexus-Point Xenas",       spellID = 1254563, spellName = "Path of the Fractured Core"   },
                    { name = "Maisara Caverns",         spellID = 1254559, spellName = "Path of Cavernous Depths"     },
                    { name = "Skyreach",                spellID = 1254557, spellName = "Path of the Skies"            },
                    { name = "Pit of Saron",            spellID = 1254555, spellName = "Path of Unyielding Blight"    },
                    { name = "Seat of the Triumvirate", spellID = 1254551, spellName = "Path of Dark Dereliction"     },
                    { name = "Algethar Academy",        spellID = 393273,  spellName = "Path of the Draconic Diploma" },
                },
            },
        },
    },
    -- ═══════════════════════════════════════════════════════════════════════════
    -- THE WAR WITHIN
    -- ═══════════════════════════════════════════════════════════════════════════
    {
        key   = "tww",
        label = "The War Within",
        seasons = {
            {
                label = "Season 3",
                dungeons = {
                    { name = "Eco-Dome Al'dani",            spellID = 1237215, spellName = "Path of the Eco-Dome"            },
                    { name = "Ara-Kara, City of Echoes",    spellID = 445417,  spellName = "Path of the Ruined City"         },
                    { name = "The Dawnbreaker",             spellID = 445414,  spellName = "Path of the Arathi Flagship"     },
                    { name = "Priory of the Sacred Flame",  spellID = 445444,  spellName = "Path of the Light's Reverence"   },
                    { name = "Operation: Floodgate",        spellID = 1216786, spellName = "Path of the Circuit Breaker"     },
                    { name = "Halls of Atonement",          spellID = 354465,  spellName = "Path of the Sinful Soul"         },
                    { name = "Tazavesh: Streets of Wonder",  spellID = 367416, spellName = "Path of the Streetwise Merchant" },
                    { name = "Tazavesh: So'leah's Gambit",  spellID = 354469, spellName = "Path of the Cunning Gambit"       },
                },
            },
            {
                label = "Season 2",
                dungeons = {
                    { name = "Cinderbrew Meadery",          spellID = 445440,  spellName = "Path of the Flaming Brewery"     },
                    { name = "Darkflame Cleft",             spellID = 445441,  spellName = "Path of the Warding Candles"     },
                    { name = "Priory of the Sacred Flame",  spellID = 445444,  spellName = "Path of the Light's Reverence"   },
                    { name = "The Rookery",                 spellID = 445443,  spellName = "Path of the Fallen Stormriders"  },
                    { name = "Mechagon: Junkyard",          spellID = 373274,  spellName = "Path of the Scrappy Mechanic"    },
                    { name = "Mechagon: Workshop",          spellID = 373274,  spellName = "Path of the Scrappy Mechanic"    },
                    { name = "Operation: Floodgate",        spellID = 1216786, spellName = "Path of the Circuit Breaker"     },
                    { name = "Theater of Pain",             spellID = 354467,  spellName = "Path of the Undefeated"     },
                },
            },
            {
                label = "Season 1",
                dungeons = {
                    { name = "Ara-Kara, City of Echoes",    spellID = 445417,  spellName = "Path of the Ruined City"         },
                    { name = "City of Threads",             spellID = 445416,  spellName = "Path of Nerubian Ascension"      },
                    { name = "The Stonevault",              spellID = 445269,  spellName = "Path of the Corrupted Foundry"              },
                    { name = "The Dawnbreaker",             spellID = 445414,  spellName = "Path of the Arathi Flagship"     },
                    { name = "Mists of Tirna Scithe",       spellID = 354464,  spellName = "Path of the Misty Forest"        },
                    { name = "The Necrotic Wake",           spellID = 354462,  spellName = "Path of the Courageous"          },
                    { name = "Siege of Boralus",            spellID = 445418,  spellName = "Path of the Besieged Harbor"          },
                    { name = "Grim Batol",                  spellID = 424153,  spellName = "Path of the Obsidian Bulwark"    },
                },
            },
        },
    },
    -- ═══════════════════════════════════════════════════════════════════════════
    -- DRAGONFLIGHT
    -- ═══════════════════════════════════════════════════════════════════════════
    {
        key   = "df",
        label = "Dragonflight",
        seasons = {
            {
                label = "Season 4",
                dungeons = {
                    { name = "Algeth'ar Academy",        spellID = 393273, spellName = "Path of the Draconic Diploma" },
                    { name = "The Azure Vault",          spellID = 393279, spellName = "Path of Arcane Secrets"       },
                    { name = "Brackenhide Hollow",       spellID = 393267, spellName = "Path of the Hollow"           },
                    { name = "Halls of Infusion",        spellID = 393283, spellName = "Path of the Titanic Reservoir"},
                    { name = "Neltharus",                spellID = 393276, spellName = "Path of the Obsidian Citadel" },
                    { name = "Ruby Life Pools",          spellID = 393262, spellName = "Path of the Clutch Defender"  },
                    { name = "The Nokhud Offensive",     spellID = 393271, spellName = "Path of the Windstorm"        },
                    { name = "Uldaman: Legacy of Tyr",   spellID = 393222, spellName = "Path of the Broken Ward"      },
                },
            },
            {
                label = "Season 3",
                dungeons = {
                    { name = "Dawn of the Infinite",     spellID = 424197, spellName = "Path of the Bronze Oathstone" },
                    { name = "Darkheart Thicket",        spellID = 424163, spellName = "Path of the Emerald Dream"    },
                    { name = "Black Rook Hold",          spellID = 424153, spellName = "Path of the Obsidian Bulwark" },
                    { name = "Waycrest Manor",           spellID = 424167, spellName = "Path of the Tidal Sage"       },
                    { name = "Atal'Dazar",               spellID = 424187, spellName = "Path of the Golden Tomb"      },
                    { name = "Everbloom",                spellID = 159901, spellName = "Path of the Iron Front"       },
                    { name = "Throne of the Tides",      spellID = 424142, spellName = "Path of the Abyssal Deluge"   },
                },
            },
            {
                label = "Season 2",
                dungeons = {
                    { name = "Brackenhide Hollow",       spellID = 393267, spellName = "Path of the Hollow"           },
                    { name = "Halls of Infusion",        spellID = 393283, spellName = "Path of the Titanic Reservoir"},
                    { name = "Freehold",                 spellID = 410071, spellName = "Path of the Freebooter"       },
                    { name = "Neltharion's Lair",        spellID = 410078, spellName = "Path of the Earth-Warder"     },
                    { name = "The Underrot",             spellID = 410074, spellName = "Path of Festering Rot"        },
                    { name = "The Vortex Pinnacle",      spellID = 410080, spellName = "Path of the Windswept Crag"   },
                    { name = "Neltharus",                spellID = 393276, spellName = "Path of the Obsidian Citadel" },
                    { name = "Uldaman: Legacy of Tyr",   spellID = 393222, spellName = "Path of the Broken Ward"      },
                },
            },
            {
                label = "Season 1",
                dungeons = {
                    { name = "Algeth'ar Academy",        spellID = 393273, spellName = "Path of the Draconic Diploma" },
                    { name = "The Azure Vault",          spellID = 393279, spellName = "Path of Arcane Secrets"       },
                    { name = "Ruby Life Pools",          spellID = 393262, spellName = "Path of the Clutch Defender"  },
                    { name = "The Nokhud Offensive",     spellID = 393271, spellName = "Path of the Windstorm"        },
                    { name = "Temple of the Jade Serpent",spellID = 131204,spellName = "Path of the Jade Serpent"     },
                    { name = "Court of Stars",           spellID = 393764, spellName = "Path of the Archmage"         },
                    { name = "Shadowmoon Burial Grounds",spellID = 159899, spellName = "Path of the Shadowmoon"       },
                    { name = "Halls of Valor",           spellID = 393766, spellName = "Path of the Valorous"          },
                },
            },
        },
    },
    -- ═══════════════════════════════════════════════════════════════════════════
    -- SHADOWLANDS
    -- ═══════════════════════════════════════════════════════════════════════════
    {
        key   = "sl",
        label = "Shadowlands",
        seasons = {
            {
                label = "Season 4",
                dungeons = {
                    { name = "Tazavesh: Streets",         spellID = 367416, spellName = "Path of the Streetwise Merchant" },
                    { name = "Tazavesh: Gambit",          spellID = 354469, spellName = "Path of the Cunning Gambit"      },
                    { name = "Mechagon: Junkyard",        spellID = 373274, spellName = "Path of the Scrappy Mechanic"    },
                    { name = "Mechagon: Workshop",        spellID = 373274, spellName = "Path of the Scrappy Mechanic"    },
                    { name = "Return to Karazhan: Lower", spellID = 373262, spellName = "Path of the Fallen Guardian"     },
                    { name = "Return to Karazhan: Upper", spellID = 373262, spellName = "Path of the Fallen Guardian"     },
                    { name = "Iron Docks",                spellID = 159901, spellName = "Path of the Iron Front"          },
                    { name = "Grimrail Depot",            spellID = 159900, spellName = "Path of the Iron Express"        },
                },
            },
            {
                label = "Seasons 1-3",
                dungeons = {
                    { name = "Halls of Atonement",        spellID = 354465, spellName = "Path of the Sinful Soul"         },
                    { name = "Sanguine Depths",           spellID = 354466, spellName = "Path of the Sanguine Depths"     },
                    { name = "Spires of Ascension",       spellID = 354468, spellName = "Path of the Ascended"            },
                    { name = "The Necrotic Wake",         spellID = 354462, spellName = "Path of the Courageous"          },
                    { name = "Theater of Pain",           spellID = 354467, spellName = "Path of the Undefeated"          },
                    { name = "Plaguefall",                spellID = 354463, spellName = "Path of the Plagued"             },
                    { name = "De Other Side",             spellID = 354467, spellName = "Path of the Other Side"          },
                    { name = "Mists of Tirna Scithe",     spellID = 354464, spellName = "Path of the Misty Forest"        },
                },
            },
        },
    },
}

-- Backwards compat
A.DungeonTeleports = A.TeleportExpansions[1].seasons[1].dungeons
