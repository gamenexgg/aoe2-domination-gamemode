
## 1. TL;DR
- 6 villagers instead of 3 villagers for every map
- A king in every town center at the start of the map, if the king dies, the player loses
- Capture Points, locations which have to be captured, add points to a per-player/per-team counter. If a predefined number is reached, the player (or team) wins
## 2. Concept
Domination (short from "DOM") is a faster-paced Age of Empires II game mode made by Gamenex. Its goal is to keep as true to the original Random Match style, while introducing elements which encourage different playstyles, more risky plays and snipes. It is a mix between the 2 traditional game modes from AoE2 Random Map & Regicide with slight adjustments in addition to a game mode primarily known from shooter games called Conquest, to add deeper variety especially into 2vs2 and 3vs3 team games

## 3. Overview
Relic and wonder victories are disabled. Every map starts with 6 villagers instead of 3, as we are adding another win condition which requires early additional investments. Every player also starts with a king in their town center. When their king dies, the player is defeated. In team games, the other players are still able to play. Capture Points are locations on the map which can be captured and add points to the specific player (1vs1) and teams (2vs2, 3vs3, 4vs4). Periodically (every 5 seconds in the Dark Age, down to every 2 seconds in the Imperial Age), 1 point is added to the total player/team counter. Once the required amount of points is earned, the player (or whole team) wins the map.

## 4. Game Elements

### 4.1 Additional Villagers
Each player starts with 6 Villagers instead of 3 Villagers in comparison with a default Random Map match
### 4.2 Kings
Ever player has a king for the game
#### 4.2.1 Spawn
The king spawns in the Town Center of the player
#### 4.2.2 Killing
Killing the king will eliminate the player. In a team game, only the player is eliminated, but the rest of the team is still able to continue.
### 4.3 Capture Points
Capture Points are locations on the map which have to be conquered by a player or team to earn points towards a counter. Each capture point has 8 torches around its 6 tile radius to mark the location on the map. There is either a single Capture Point or multiple ones per map. There can be a maximum of 4 Capture Points per map.
#### 4.3.1 Capturing
A Capture Point can only be captured by **Military Units**. To capture a Capture Point, a unit has to stands within the Capture Point Radius. When a Capture Point is captured, it takes the color of the player who captured the point. By default, Capture Points are Neutral ("Gaia"). Capturing a point takes 10 ingame seconds. A point can only be captured if there are more friendly than enemy units within the radius. If a player is actively capturing a Capture Point but leaves the circle or is countered by an overtaking while capturing it, the current progress still counts.

**Initial scout units such as Scouts, Eagle Warriors, Camel Scouts etc are not able to capture a point**
#### 4.3.2 Holding
Once a Capture Point was captured, holding a capture point does not require units within its radius anymore. Its part of the player/team as long as it is not overtaken by an opponent.

If a player dies while holding a Capture Point in a team game, the Capture Point will be transfered to the next available team member.
#### 4.3.3 Overtaking
To overtake a Capture Point, an enemy player (or team) needs to have at least the same amount of military units within the capture point radius. Overtaking a spot requires the opponent or team to stay within the circle for another 10 ingame seconds, when the location turns back into Neutral ("Gaia"). Afterwards, a normal Capturing event starts. If a player started a successful overtake but lost units during it, the overtake (and regeneration) stops until all enemy units are out of the radius.
#### 4.3.4 Points
Points are assigned periodically. The period depends on the age of the player or team holding the Capture Point and is counted from the moment the point was captured:
- Dark Age: 1 point every 5 ingame seconds
- Feudal Age: 1 point every 4 ingame seconds
- Castle Age: 1 point every 3 ingame seconds
- Imperial Age: 1 point every 2 ingame seconds
- In team games, a faster period only applies once all remaining team members have reached that age. As long as one team member is still in a lower age, the whole team is awarded points at the period of that lower age.
- If multiple capture points are on the map, only a % of the point is added to the respective player/team. As example, with 2 capture points, 0.5 points are added per period. With 3, it would be 0.33 or 4 a total of 0.25 per point.
- While a Capture Point is being overtaken, points are still awarded. Once the Capture Point turns Neutral, no points are awarded anymore
#### 4.3.5 Winning
When a player or team reaches 500 points, the player or respectively the whole team wins the match.
#### 4.3.6 Building
Building inside the Capture Point is disabled through terrain
### 5. Nomad Maps
Nomad-style maps are not supported as Domination requires a Town Center to garrison the initial King.