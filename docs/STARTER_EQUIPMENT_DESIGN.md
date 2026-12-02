# Starter Equipment — Fair First-Run Loadout

Every new hunter starts with six equipped permanent gear pieces, following the accessible starter-equipment pattern of action roguelikes such as Archero. These are original Dark Summoner items.

| Slot | Starter item | Bonus |
|---|---|---:|
| Weapon | Shadow Dagger | +3 ATK, +8% crit, +15% attack speed |
| Helmet | Wanderer's Hood | +8 max HP |
| Armor | Pilgrim's Vest | +14 max HP |
| Boots | Ashwalker Boots | +4 movement speed |
| Amulet | Soul-Thread Charm | +1 ATK |
| Ring | Dull Signet | +6 max HP |

The starter kit contributes +4 flat ATK, +28 max HP, +8 percentage points of crit, +15% attack speed and +4 movement speed including the existing Shadow Dagger. It has no set bonus or passive effect.

## Migration

The profile setting `starter_gear_v2_granted` prevents repeated grants. New profiles receive all six items. Existing profiles retain their inventory and equipment; the migration fills only slots for which they have never owned an item. It does not overwrite equipped gear or force-equip an item that the player previously unequipped.

Starter equipment is permanent gear, separate from run-only altar items. Higher-tier pieces remain earned through encounters, trials, bosses and the earned-currency Blacksmith.
