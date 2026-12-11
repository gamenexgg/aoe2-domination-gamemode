// Domination game mode (Gamenex). Load it from an RMS with: #includeXS domination.xs
// The RMS places one Gaia FLAG_A on every capture point (at most 4) and keeps the area clear.
// Without any FLAG_A the map centre becomes the only capture point.

const int cDomExtraVillagers = 3;
const int cDomScoreToWin = 500;
const int cDomScoreIntervalDark = 5;
const int cDomScoreIntervalFeudal = 4;
const int cDomScoreIntervalCastle = 3;
const int cDomScoreIntervalImperial = 2;
const int cDomCaptureSeconds = 10;
const float cDomPointRadius = 6.0;
const float cDomClearRadius = 7.0;
const int cDomHutGap = 3;
const int cDomTorchCount = 8;
const int cDomMaxPoints = 4;
const int cDomTimerDuration = 100000;

const int cDomPointMarkerObject = 600;
const int cDomTorchObject = 499;
const int cDomKingObject = 434;
const int cDomVillagerMaleObject = 83;
const int cDomVillagerFemaleObject = 293;
const int cDomHutObject = 1082;

// Scores are kept in twelfths so the 1/2, 1/3 and 1/4 point shares per period stay exact integers.
const int cDomScoreScale = 12;
const int cDomSlots = 9;

int gDomNumPlayers = 0;
int gDomNumPoints = 0;
int gDomNumTeams = 0;
int gDomStartGameTime = 0;
int gDomLastGameTime = 0;
int gDomStaleTicks = 0;
bool gDomTickClock = false;
int gDomClock = 0;
bool gDomGameOver = false;
int gDomNumResources = 0;

int gDomUnitScratch = -1;
int gDomTaskUnits = -1;
int gDomMilitaryClasses = -1;
int gDomPlayerTeam = -1;
int gDomPlayerKing = -1;
int gDomPlayerActive = -1;
int gDomTeamScore = -1;
int gDomPointX = -1;
int gDomPointY = -1;
int gDomPointFlag = -1;
int gDomPointTorches = -1;
int gDomPointOwnerTeam = -1;
int gDomPointOwnerPlayer = -1;
int gDomPointProgressTeam = -1;
int gDomPointProgressPlayer = -1;
int gDomPointProgress = -1;
int gDomPointTeamUnits = -1;
int gDomPointPlayerUnits = -1;
int gDomTimerTeamShown = -1;
int gDomExcludedUnits = -1;
int gDomResourceX = -1;
int gDomResourceY = -1;
int gDomObstacleId = -1;
int gDomObstacleX = -1;
int gDomObstacleY = -1;
int gDomNumObstacles = 0;
int gDomPointScoreClock = -1;
int gDomPointScoreTeam = -1;
int gDomNumExcluded = 0;
int gDomPlayerTimerScore = -1;

// Sources disagree whether xsGetPlayerUnitIds returns the array id or the unit count, so both are handled.
int domCollectUnits(int playerId = 0, int objectOrClassId = -1)
{
    xsArrayResizeInt(gDomUnitScratch, 1);
    xsArraySetInt(gDomUnitScratch, 0, -1);
    int result = xsGetPlayerUnitIds(playerId, objectOrClassId, gDomUnitScratch);
    int size = xsArrayGetSize(gDomUnitScratch);
    if (result == gDomUnitScratch)
    {
        return (size);
    }
    if ((result >= 0) && (result < size))
    {
        return (result);
    }
    return (size);
}

int domFirstUnit(int playerId = 0, int objectOrClassId = -1)
{
    int count = domCollectUnits(playerId, objectOrClassId);
    int unitId = -1;
    for (i = 0; < count)
    {
        unitId = xsArrayGetInt(gDomUnitScratch, i);
        if (unitId >= 0)
        {
            if (xsDoesUnitExist(unitId) == true)
            {
                return (unitId);
            }
        }
    }
    return (-1);
}

bool domIsUnitAlive(int unitId = -1, int playerId = -1)
{
    if (unitId < 0)
    {
        return (false);
    }
    if (xsDoesUnitExist(unitId) == false)
    {
        return (false);
    }
    if (xsGetUnitOwner(unitId) != playerId)
    {
        return (false);
    }
    if (xsGetUnitHitpoints(unitId) <= 0.0)
    {
        return (false);
    }
    return (true);
}

float domDistanceSquared(vector position = vector(-1.0, -1.0, -1.0), float x = 0.0, float y = 0.0)
{
    float dx = xsVectorGetX(position) - x;
    float dy = xsVectorGetY(position) - y;
    return ((dx * dx) + (dy * dy));
}

// A "%" in a player name would break the timer text, which is formatted like a printf string.
string domPlayerName(int playerId = 0)
{
    return (strReplace(xsGetPlayerName(playerId), "%", ""));
}

int domActiveTeamCount()
{
    int count = 0;
    bool teamActive = false;
    for (t = 1; <= gDomNumPlayers)
    {
        if (xsArrayGetInt(gDomPlayerTeam, t) == t)
        {
            teamActive = false;
            for (p = 1; <= gDomNumPlayers)
            {
                if ((xsArrayGetInt(gDomPlayerTeam, p) == t) && (xsArrayGetBool(gDomPlayerActive, p) == true))
                {
                    teamActive = true;
                }
            }
            if (teamActive == true)
            {
                count++;
            }
        }
    }
    return (count);
}

void domRetirePlayer(int playerId = 0)
{
    xsArraySetBool(gDomPlayerActive, playerId, false);
    if (domActiveTeamCount() <= 1)
    {
        gDomGameOver = true;
    }
}

void domSetupClassLists()
{
    gDomMilitaryClasses = xsArrayCreateInt(23, -1, "domMilitaryClasses");
    xsArraySetInt(gDomMilitaryClasses, 0, cArcherClass);
    xsArraySetInt(gDomMilitaryClasses, 1, cInfantryClass);
    xsArraySetInt(gDomMilitaryClasses, 2, cCavalryClass);
    xsArraySetInt(gDomMilitaryClasses, 3, cSiegeWeaponClass);
    xsArraySetInt(gDomMilitaryClasses, 4, cConquistadorClass);
    xsArraySetInt(gDomMilitaryClasses, 5, cWarElephantClass);
    xsArraySetInt(gDomMilitaryClasses, 6, cHeroClass);
    xsArraySetInt(gDomMilitaryClasses, 7, cElephantArcherClass);
    xsArraySetInt(gDomMilitaryClasses, 8, cPhalanxClass);
    xsArraySetInt(gDomMilitaryClasses, 9, cPetardClass);
    xsArraySetInt(gDomMilitaryClasses, 10, cCavalryArcherClass);
    xsArraySetInt(gDomMilitaryClasses, 11, cHandCannoneerClass);
    xsArraySetInt(gDomMilitaryClasses, 12, cTwoHandedSwordsmanClass);
    xsArraySetInt(gDomMilitaryClasses, 13, cPikemanClass);
    xsArraySetInt(gDomMilitaryClasses, 14, cScoutCavalryClass);
    xsArraySetInt(gDomMilitaryClasses, 15, cSpearmanClass);
    xsArraySetInt(gDomMilitaryClasses, 16, cPackedUnitClass);
    xsArraySetInt(gDomMilitaryClasses, 17, cUnpackedSiegeUnitClass);
    xsArraySetInt(gDomMilitaryClasses, 18, cScorpionClass);
    xsArraySetInt(gDomMilitaryClasses, 19, cRaiderClass);
    xsArraySetInt(gDomMilitaryClasses, 20, cCavalryRaiderClass);
    xsArraySetInt(gDomMilitaryClasses, 21, cMonkClass);
    xsArraySetInt(gDomMilitaryClasses, 22, cMonkWithRelicClass);
}

void domSetupTeams()
{
    int team = 0;
    for (p = 1; <= gDomNumPlayers)
    {
        team = p;
        for (q = 1; < p)
        {
            if ((team == p) && (xsGetDiplomacy(p, q) == cDiplomacyAlly) && (xsGetDiplomacy(q, p) == cDiplomacyAlly))
            {
                team = xsArrayGetInt(gDomPlayerTeam, q);
            }
        }
        xsArraySetInt(gDomPlayerTeam, p, team);
        if (team == p)
        {
            gDomNumTeams++;
        }
    }
}

int domFindTownCenter(int playerId = 0)
{
    int townCenter = domFirstUnit(playerId, 109);
    if (townCenter < 0)
    {
        townCenter = domFirstUnit(playerId, 71);
    }
    if (townCenter < 0)
    {
        townCenter = domFirstUnit(playerId, 141);
    }
    if (townCenter < 0)
    {
        townCenter = domFirstUnit(playerId, 142);
    }
    return (townCenter);
}

int domSpawnNear(int objectId = -1, int playerId = 0, vector center = vector(-1.0, -1.0, -1.0), float startRadius = 3.0)
{
    float mapWidth = 0.0 + xsGetMapWidth();
    float mapHeight = 0.0 + xsGetMapHeight();
    float radius = startRadius;
    float angle = 0.0;
    float x = 0.0;
    float y = 0.0;
    int unitId = -1;
    for (ringIndex = 0; < 4)
    {
        for (stepIndex = 0; < 16)
        {
            angle = 0.3926991 * stepIndex;
            x = xsVectorGetX(center) + (radius * cos(angle));
            y = xsVectorGetY(center) + (radius * sin(angle));
            if ((x > 1.0) && (y > 1.0) && (x < (mapWidth - 1.0)) && (y < (mapHeight - 1.0)))
            {
                unitId = xsCreateUnit(objectId, playerId, xsVectorSet(x, y, -1.0), false, false, true);
                if (unitId >= 0)
                {
                    return (unitId);
                }
            }
        }
        radius = radius + 1.0;
    }
    return (-1);
}

void domGarrisonKing(int kingId = -1, int townCenterId = -1)
{
    xsSetUnitProperty(kingId, cUnitGarrisonedInId, 0.0 + townCenterId, 1);
    if (xsGetGarrisonedInUnitId(kingId) == townCenterId)
    {
        return;
    }
    xsArraySetInt(gDomTaskUnits, 0, kingId);
    xsTaskUnits(gDomTaskUnits, cActionTypeGarrison, xsGetUnitPosition(townCenterId), townCenterId);
}

// Trees, mines, berry bushes and cliffs are gathered once at game start, because both the capture point clean-up and
// the hut placement need them and a full scan of every tree is the most expensive query of the script.
void domCollectObstacles()
{
    int classId = -1;
    int count = 0;
    int unitId = -1;
    vector position = vector(-1.0, -1.0, -1.0);
    gDomNumObstacles = 0;
    for (c = 0; < 6)
    {
        if (c == 0)
        {
            classId = cTreeClass;
        }
        else if (c == 1)
        {
            classId = cGoldMine;
        }
        else if (c == 2)
        {
            classId = cStoneMineClass;
        }
        else if (c == 3)
        {
            classId = cOreMineClass;
        }
        else if (c == 4)
        {
            classId = cForageBushClass;
        }
        else
        {
            classId = cCliffClass;
        }
        count = domCollectUnits(0, classId);
        for (i = 0; < count)
        {
            unitId = xsArrayGetInt(gDomUnitScratch, i);
            if (unitId >= 0)
            {
                position = xsGetUnitPosition(unitId);
                if (gDomNumObstacles >= xsArrayGetSize(gDomObstacleId))
                {
                    xsArrayResizeInt(gDomObstacleId, gDomNumObstacles * 2);
                    xsArrayResizeFloat(gDomObstacleX, gDomNumObstacles * 2);
                    xsArrayResizeFloat(gDomObstacleY, gDomNumObstacles * 2);
                }
                xsArraySetInt(gDomObstacleId, gDomNumObstacles, unitId);
                xsArraySetFloat(gDomObstacleX, gDomNumObstacles, xsVectorGetX(position));
                xsArraySetFloat(gDomObstacleY, gDomNumObstacles, xsVectorGetY(position));
                gDomNumObstacles++;
            }
        }
    }
}

void domCollectResourcesNear(float x = 0.0, float y = 0.0, float range = 0.0)
{
    float limit = range * range;
    float ox = 0.0;
    float oy = 0.0;
    gDomNumResources = 0;
    for (i = 0; < gDomNumObstacles)
    {
        if (xsArrayGetInt(gDomObstacleId, i) >= 0)
        {
            ox = xsArrayGetFloat(gDomObstacleX, i);
            oy = xsArrayGetFloat(gDomObstacleY, i);
            if ((((ox - x) * (ox - x)) + ((oy - y) * (oy - y))) <= limit)
            {
                if (gDomNumResources >= xsArrayGetSize(gDomResourceX))
                {
                    xsArrayResizeFloat(gDomResourceX, gDomNumResources * 2);
                    xsArrayResizeFloat(gDomResourceY, gDomNumResources * 2);
                }
                xsArraySetFloat(gDomResourceX, gDomNumResources, ox);
                xsArraySetFloat(gDomResourceY, gDomNumResources, oy);
                gDomNumResources++;
            }
        }
    }
}

// Keeps one free tile between the hut and any tree, mine, berry bush or cliff, so it never blocks a resource.
bool domHutSpotIsClear(float x = 0.0, float y = 0.0, float halfSize = 1.0)
{
    float clearance = halfSize + 1.5;
    for (i = 0; < gDomNumResources)
    {
        if ((abs(xsArrayGetFloat(gDomResourceX, i) - x) < clearance) && (abs(xsArrayGetFloat(gDomResourceY, i) - y) < clearance))
        {
            return (false);
        }
    }
    return (true);
}

float domSnapToGrid(float value = 0.0, float offset = 0.0)
{
    return (floor(value - offset + 0.5) + offset);
}

// The hut keeps cDomHutGap free tiles to the Town Center for farms. Spots are tried on square rings around the Town
// Center, starting on the side facing away from the map centre.
int domSpawnHut(int playerId = 0, int townCenter = -1)
{
    vector center = xsGetUnitPosition(townCenter);
    float cx = xsVectorGetX(center);
    float cy = xsVectorGetY(center);
    float mapWidth = 0.0 + xsGetMapWidth();
    float mapHeight = 0.0 + xsGetMapHeight();
    float townCenterHalf = xsGetUnitAttribute(townCenter, cUnitSizeX);
    float hutHalf = xsGetObjectAttribute(playerId, cDomHutObject, cUnitSizeX);
    float gridOffset = 0.0;
    float awayAngle = atan2(cy - (mapHeight / 2.0), cx - (mapWidth / 2.0));
    float minRing = 0.0;
    float ring = 0.0;
    float angle = 0.0;
    float dirX = 0.0;
    float dirY = 0.0;
    float scale = 0.0;
    float hx = 0.0;
    float hy = 0.0;
    int hutWidth = 0;
    int stepCount = 0;
    int hut = -1;
    if (townCenterHalf < 1.0)
    {
        townCenterHalf = 2.0;
    }
    if (hutHalf < 0.5)
    {
        hutHalf = 1.0;
    }
    hutWidth = (hutHalf * 2.0) + 0.5;
    if ((hutWidth % 2) == 1)
    {
        gridOffset = 0.5;
    }
    minRing = townCenterHalf + cDomHutGap + hutHalf;
    domCollectResourcesNear(cx, cy, minRing + 8.0);
    for (extra = 0; < 3)
    {
        ring = minRing + extra;
        for (k = 0; < 16)
        {
            stepCount = (k + 1) / 2;
            if ((k % 2) == 0)
            {
                angle = awayAngle + (0.3926991 * stepCount);
            }
            else
            {
                angle = awayAngle - (0.3926991 * stepCount);
            }
            dirX = cos(angle);
            dirY = sin(angle);
            if (abs(dirX) > abs(dirY))
            {
                scale = ring / abs(dirX);
            }
            else
            {
                scale = ring / abs(dirY);
            }
            hx = domSnapToGrid(cx + (dirX * scale), gridOffset);
            hy = domSnapToGrid(cy + (dirY * scale), gridOffset);
            if ((abs(hx - cx) >= (minRing - 0.01)) || (abs(hy - cy) >= (minRing - 0.01)))
            {
                if ((hx > (hutHalf + 1.0)) && (hy > (hutHalf + 1.0)) && (hx < (mapWidth - hutHalf - 1.0)) && (hy < (mapHeight - hutHalf - 1.0)))
                {
                    if (domHutSpotIsClear(hx, hy, hutHalf) == true)
                    {
                        hut = xsCreateUnit(cDomHutObject, playerId, xsVectorSet(hx, hy, -1.0), false, false, true);
                        if (hut >= 0)
                        {
                            return (hut);
                        }
                    }
                }
            }
        }
    }
    return (-1);
}

void domSetupPlayers()
{
    int townCenter = -1;
    int anchor = -1;
    int king = -1;
    vector center = vector(-1.0, -1.0, -1.0);
    for (p = 1; <= gDomNumPlayers)
    {
        xsArraySetBool(gDomPlayerActive, p, xsGetPlayerInGame(p));
        townCenter = domFindTownCenter(p);
        anchor = townCenter;
        king = -1;
        if (anchor < 0)
        {
            anchor = domFirstUnit(p, cVillagerClass);
        }
        if (anchor >= 0)
        {
            center = xsGetUnitPosition(anchor);
            for (v = 0; < cDomExtraVillagers)
            {
                if ((v % 2) == 0)
                {
                    domSpawnNear(cDomVillagerFemaleObject, p, center, 3.0);
                }
                else
                {
                    domSpawnNear(cDomVillagerMaleObject, p, center, 3.0);
                }
            }
            king = domFirstUnit(p, cDomKingObject);
            if (king < 0)
            {
                king = domSpawnNear(cDomKingObject, p, center, 3.0);
            }
            xsArraySetInt(gDomPlayerKing, p, king);
            if ((king >= 0) && (townCenter >= 0))
            {
                domGarrisonKing(king, townCenter);
            }
            if (townCenter >= 0)
            {
                domSpawnHut(p, townCenter);
            }
        }
    }
}

void domClearPointArea(float x = 0.0, float y = 0.0)
{
    float limit = cDomClearRadius * cDomClearRadius;
    float ox = 0.0;
    float oy = 0.0;
    for (i = 0; < gDomNumObstacles)
    {
        if (xsArrayGetInt(gDomObstacleId, i) >= 0)
        {
            ox = xsArrayGetFloat(gDomObstacleX, i);
            oy = xsArrayGetFloat(gDomObstacleY, i);
            if ((((ox - x) * (ox - x)) + ((oy - y) * (oy - y))) <= limit)
            {
                xsRemoveUnit(xsArrayGetInt(gDomObstacleId, i));
                xsArraySetInt(gDomObstacleId, i, -1);
            }
        }
    }
}

void domProtectMarker(int unitId = -1)
{
    if (unitId >= 0)
    {
        xsSetUnitProperty(unitId, cUnitDeletable, 0.0);
        xsSetUnitProperty(unitId, cUnitAttackable, 0.0);
        xsSetUnitProperty(unitId, cUnitTargetable, 0.0);
    }
}

// Map x grows up-right and y down-right on screen, so a growing angle runs clockwise and 7/4 pi is the top torch.
vector domTorchPosition(int pt = 0, int torchIndex = 0)
{
    float angle = 5.4977871 + ((6.2831853 / cDomTorchCount) * torchIndex);
    float x = xsArrayGetFloat(gDomPointX, pt) + (cDomPointRadius * cos(angle));
    float y = xsArrayGetFloat(gDomPointY, pt) + (cDomPointRadius * sin(angle));
    return (xsVectorSet(x, y, -1.0));
}

int domCreateMarker(int objectId = -1, int playerId = 0, vector position = vector(-1.0, -1.0, -1.0))
{
    int unitId = xsCreateUnit(objectId, playerId, position, false, false, false);
    domProtectMarker(unitId);
    return (unitId);
}

void domPlaceTorches(int pt = 0)
{
    for (t = 0; < cDomTorchCount)
    {
        xsArraySetInt(gDomPointTorches, (pt * cDomTorchCount) + t, domCreateMarker(cDomTorchObject, 0, domTorchPosition(pt, t)));
    }
}

void domAddPoint(int flag = -1)
{
    if (gDomNumPoints < cDomMaxPoints)
    {
        xsArraySetInt(gDomPointFlag, gDomNumPoints, flag);
        gDomNumPoints++;
    }
    else
    {
        xsRemoveUnit(flag);
    }
}

void domFindMarkers()
{
    int count = domCollectUnits(0, cDomPointMarkerObject);
    int unitId = -1;
    for (i = 0; < count)
    {
        unitId = xsArrayGetInt(gDomUnitScratch, i);
        if (unitId >= 0)
        {
            if (xsDoesUnitExist(unitId) == true)
            {
                domAddPoint(unitId);
            }
        }
    }
    if (gDomNumPoints == 0)
    {
        count = domCollectUnits(0, cFlagClass);
        for (j = 0; < count)
        {
            unitId = xsArrayGetInt(gDomUnitScratch, j);
            if (unitId >= 0)
            {
                if (xsGetUnitObjectId(unitId) == cDomPointMarkerObject)
                {
                    domAddPoint(unitId);
                }
            }
        }
    }
}

void domSetupCapturePoints()
{
    float x = 0.0;
    float y = 0.0;
    vector position = vector(-1.0, -1.0, -1.0);
    domFindMarkers();
    if (gDomNumPoints == 0)
    {
        x = 0.5 + (xsGetMapWidth() / 2);
        y = 0.5 + (xsGetMapHeight() / 2);
        xsArraySetInt(gDomPointFlag, 0, xsCreateUnit(cDomPointMarkerObject, 0, xsVectorSet(x, y, -1.0), false, false, false));
        xsArraySetFloat(gDomPointX, 0, x);
        xsArraySetFloat(gDomPointY, 0, y);
        gDomNumPoints = 1;
    }
    else
    {
        for (pt = 0; < gDomNumPoints)
        {
            position = xsGetUnitPosition(xsArrayGetInt(gDomPointFlag, pt));
            xsArraySetFloat(gDomPointX, pt, xsVectorGetX(position));
            xsArraySetFloat(gDomPointY, pt, xsVectorGetY(position));
        }
    }
    for (p = 0; < gDomNumPoints)
    {
        domClearPointArea(xsArrayGetFloat(gDomPointX, p), xsArrayGetFloat(gDomPointY, p));
        domPlaceTorches(p);
        domProtectMarker(xsArrayGetInt(gDomPointFlag, p));
    }
}

void domCheckKings()
{
    int king = -1;
    for (p = 1; <= gDomNumPlayers)
    {
        if (xsArrayGetBool(gDomPlayerActive, p) == true)
        {
            if (xsGetPlayerInGame(p) == false)
            {
                domRetirePlayer(p);
            }
            else
            {
                king = xsArrayGetInt(gDomPlayerKing, p);
                if (king >= 0)
                {
                    if (domIsUnitAlive(king, p) == false)
                    {
                        domRetirePlayer(p);
                        xsDeclareVictory(p, false);
                    }
                }
            }
        }
    }
}

bool domIsExcluded(int unitId = -1)
{
    for (i = 0; < gDomNumExcluded)
    {
        if (xsArrayGetInt(gDomExcludedUnits, i) == unitId)
        {
            return (true);
        }
    }
    return (false);
}

// The starting scouts (Scout Cavalry, Eagle Scout, Camel Scout, ...) may not capture. They are excluded by unit id,
// which stays the same through upgrades and conversion, so later units of the same type still count.
void domExcludeStartingUnits()
{
    int count = 0;
    int unitId = -1;
    for (p = 1; <= gDomNumPlayers)
    {
        for (c = 0; < xsArrayGetSize(gDomMilitaryClasses))
        {
            count = domCollectUnits(p, xsArrayGetInt(gDomMilitaryClasses, c));
            for (u = 0; < count)
            {
                unitId = xsArrayGetInt(gDomUnitScratch, u);
                if ((domIsUnitAlive(unitId, p) == true) && (domIsExcluded(unitId) == false))
                {
                    if (gDomNumExcluded >= xsArrayGetSize(gDomExcludedUnits))
                    {
                        xsArrayResizeInt(gDomExcludedUnits, gDomNumExcluded * 2);
                    }
                    xsArraySetInt(gDomExcludedUnits, gDomNumExcluded, unitId);
                    gDomNumExcluded++;
                }
            }
        }
    }
}

void domCountUnits()
{
    int slots = gDomNumPoints * cDomSlots;
    int team = -1;
    int count = 0;
    int unitId = -1;
    int index = 0;
    int validity = 0;
    vector position = vector(-1.0, -1.0, -1.0);
    float radiusSquared = cDomPointRadius * cDomPointRadius;
    for (i = 0; < slots)
    {
        xsArraySetInt(gDomPointTeamUnits, i, 0);
        xsArraySetInt(gDomPointPlayerUnits, i, 0);
    }
    for (p = 1; <= gDomNumPlayers)
    {
        if (xsGetPlayerInGame(p) == true)
        {
            team = xsArrayGetInt(gDomPlayerTeam, p);
            for (c = 0; < xsArrayGetSize(gDomMilitaryClasses))
            {
                count = domCollectUnits(p, xsArrayGetInt(gDomMilitaryClasses, c));
                for (u = 0; < count)
                {
                    unitId = xsArrayGetInt(gDomUnitScratch, u);
                    if (unitId >= 0)
                    {
                        // Most units are far from every point, so the cheaper position test runs before the unit checks.
                        position = xsGetUnitPosition(unitId);
                        validity = 0;
                        for (pt = 0; < gDomNumPoints)
                        {
                            if (domDistanceSquared(position, xsArrayGetFloat(gDomPointX, pt), xsArrayGetFloat(gDomPointY, pt)) <= radiusSquared)
                            {
                                if (validity == 0)
                                {
                                    validity = 2;
                                    if ((domIsUnitAlive(unitId, p) == true) && (domIsExcluded(unitId) == false))
                                    {
                                        validity = 1;
                                    }
                                }
                                if (validity == 1)
                                {
                                    index = (pt * cDomSlots) + team;
                                    xsArraySetInt(gDomPointTeamUnits, index, xsArrayGetInt(gDomPointTeamUnits, index) + 1);
                                    index = (pt * cDomSlots) + p;
                                    xsArraySetInt(gDomPointPlayerUnits, index, xsArrayGetInt(gDomPointPlayerUnits, index) + 1);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

int domTopPlayerAtPoint(int pt = 0, int team = 0)
{
    int best = team;
    int bestCount = 0;
    int count = 0;
    for (p = 1; <= gDomNumPlayers)
    {
        if (xsArrayGetInt(gDomPlayerTeam, p) == team)
        {
            count = xsArrayGetInt(gDomPointPlayerUnits, (pt * cDomSlots) + p);
            if (count > bestCount)
            {
                best = p;
                bestCount = count;
            }
        }
    }
    return (best);
}

void domValidateOwner(int pt = 0)
{
    int team = xsArrayGetInt(gDomPointOwnerTeam, pt);
    int replacement = -1;
    if (team < 1)
    {
        return;
    }
    if (xsGetPlayerInGame(xsArrayGetInt(gDomPointOwnerPlayer, pt)) == true)
    {
        return;
    }
    for (p = 1; <= gDomNumPlayers)
    {
        if ((replacement < 0) && (xsArrayGetInt(gDomPlayerTeam, p) == team) && (xsGetPlayerInGame(p) == true))
        {
            replacement = p;
        }
    }
    if (replacement > 0)
    {
        xsArraySetInt(gDomPointOwnerPlayer, pt, replacement);
    }
    else
    {
        xsArraySetInt(gDomPointOwnerTeam, pt, -1);
        xsArraySetInt(gDomPointOwnerPlayer, pt, 0);
    }
}

void domUpdatePoint(int pt = 0, int elapsed = 0)
{
    int base = pt * cDomSlots;
    int owner = xsArrayGetInt(gDomPointOwnerTeam, pt);
    int progressTeam = xsArrayGetInt(gDomPointProgressTeam, pt);
    int previousProgressTeam = progressTeam;
    int progressPlayer = xsArrayGetInt(gDomPointProgressPlayer, pt);
    int progress = xsArrayGetInt(gDomPointProgress, pt);
    int total = 0;
    int ownerCount = 0;
    int bestTeam = -1;
    int bestCount = 0;
    bool bestTied = false;
    int count = 0;
    int advancingTeam = -1;

    for (t = 1; <= gDomNumPlayers)
    {
        count = xsArrayGetInt(gDomPointTeamUnits, base + t);
        total = total + count;
        if (t == owner)
        {
            ownerCount = count;
        }
        else if (count > bestCount)
        {
            bestTeam = t;
            bestCount = count;
            bestTied = false;
        }
        else if ((count == bestCount) && (count > 0))
        {
            bestTied = true;
        }
    }

    if ((bestTeam > 0) && (bestTied == false))
    {
        if (owner < 1)
        {
            if (bestCount > (total - bestCount))
            {
                advancingTeam = bestTeam;
            }
        }
        else if (bestCount >= ownerCount)
        {
            advancingTeam = bestTeam;
        }
    }

    if (advancingTeam > 0)
    {
        if ((progressTeam < 1) || (progressTeam == advancingTeam))
        {
            progressTeam = advancingTeam;
            progress = progress + elapsed;
        }
        else
        {
            progress = progress - elapsed;
        }
    }
    else if (progressTeam > 0)
    {
        // A contested point keeps its progress; an abandoned one loses it at capture speed.
        if (xsArrayGetInt(gDomPointTeamUnits, base + progressTeam) == 0)
        {
            progress = progress - elapsed;
        }
    }

    if (progress <= 0)
    {
        progress = 0;
        progressTeam = advancingTeam;
    }

    if (progressTeam < 1)
    {
        progressPlayer = 0;
    }
    else if ((progressTeam != previousProgressTeam) || (xsGetPlayerInGame(progressPlayer) == false))
    {
        progressPlayer = domTopPlayerAtPoint(pt, progressTeam);
    }

    if ((progressTeam > 0) && (progress >= cDomCaptureSeconds))
    {
        if (owner < 1)
        {
            xsArraySetInt(gDomPointOwnerTeam, pt, progressTeam);
            xsArraySetInt(gDomPointOwnerPlayer, pt, progressPlayer);
        }
        else
        {
            xsArraySetInt(gDomPointOwnerTeam, pt, -1);
            xsArraySetInt(gDomPointOwnerPlayer, pt, 0);
        }
        progress = 0;
        progressTeam = -1;
        progressPlayer = 0;
    }

    xsArraySetInt(gDomPointProgressTeam, pt, progressTeam);
    xsArraySetInt(gDomPointProgressPlayer, pt, progressPlayer);
    xsArraySetInt(gDomPointProgress, pt, progress);
}

int domFindMarkerAt(int objectId = -1, vector position = vector(-1.0, -1.0, -1.0))
{
    int count = 0;
    int unitId = -1;
    for (p = 0; <= gDomNumPlayers)
    {
        count = domCollectUnits(p, objectId);
        for (u = 0; < count)
        {
            unitId = xsArrayGetInt(gDomUnitScratch, u);
            if (unitId >= 0)
            {
                if (domDistanceSquared(xsGetUnitPosition(unitId), xsVectorGetX(position), xsVectorGetY(position)) < 1.0)
                {
                    return (unitId);
                }
            }
        }
    }
    return (-1);
}

// If a changed owner ever hands out a new unit id, the marker is found again by position instead of duplicated.
int domSyncMarker(int unitId = -1, int objectId = -1, int owner = 0, vector position = vector(-1.0, -1.0, -1.0), bool flash = false)
{
    if (unitId >= 0)
    {
        if (xsDoesUnitExist(unitId) == false)
        {
            unitId = -1;
        }
    }
    if (unitId < 0)
    {
        unitId = domFindMarkerAt(objectId, position);
    }
    if (unitId < 0)
    {
        return (domCreateMarker(objectId, owner, position));
    }
    if (xsGetUnitOwner(unitId) != owner)
    {
        xsSetUnitOwner(unitId, owner, flash);
        if (xsDoesUnitExist(unitId) == false)
        {
            unitId = domFindMarkerAt(objectId, position);
        }
        domProtectMarker(unitId);
    }
    return (unitId);
}

int domChangedTorchCount(int pt = 0)
{
    if (xsArrayGetInt(gDomPointProgressTeam, pt) < 1)
    {
        return (0);
    }
    return (((xsArrayGetInt(gDomPointProgress, pt) * cDomTorchCount) + (cDomCaptureSeconds / 2)) / cDomCaptureSeconds);
}

// Torches show progress clockwise from the top: capturing colours them in, overtaking turns them back to Gaia.
void domSyncMarkers(int pt = 0)
{
    int ownerTeam = xsArrayGetInt(gDomPointOwnerTeam, pt);
    int owner = xsArrayGetInt(gDomPointOwnerPlayer, pt);
    int progressPlayer = xsArrayGetInt(gDomPointProgressPlayer, pt);
    int changed = domChangedTorchCount(pt);
    int torchOwner = 0;
    int index = 0;
    vector center = xsVectorSet(xsArrayGetFloat(gDomPointX, pt), xsArrayGetFloat(gDomPointY, pt), -1.0);
    xsArraySetInt(gDomPointFlag, pt, domSyncMarker(xsArrayGetInt(gDomPointFlag, pt), cDomPointMarkerObject, owner, center, true));
    for (t = 0; < cDomTorchCount)
    {
        if (ownerTeam < 1)
        {
            torchOwner = 0;
            if (t < changed)
            {
                torchOwner = progressPlayer;
            }
        }
        else
        {
            torchOwner = owner;
            if (t < changed)
            {
                torchOwner = 0;
            }
        }
        index = (pt * cDomTorchCount) + t;
        xsArraySetInt(gDomPointTorches, index, domSyncMarker(xsArrayGetInt(gDomPointTorches, index), cDomTorchObject, torchOwner, domTorchPosition(pt, t), false));
    }
}

// A team scores at the pace of its least advanced active member.
int domTeamScoreInterval(int team = 0)
{
    int age = cImperialAge;
    int playerAge = 0;
    for (p = 1; <= gDomNumPlayers)
    {
        if ((xsArrayGetInt(gDomPlayerTeam, p) == team) && (xsArrayGetBool(gDomPlayerActive, p) == true))
        {
            playerAge = xsPlayerAttribute(p, cAttributeCurrentAge);
            if (playerAge < age)
            {
                age = playerAge;
            }
        }
    }
    if (age >= cImperialAge)
    {
        return (cDomScoreIntervalImperial);
    }
    if (age == cCastleAge)
    {
        return (cDomScoreIntervalCastle);
    }
    if (age == cFeudalAge)
    {
        return (cDomScoreIntervalFeudal);
    }
    return (cDomScoreIntervalDark);
}

// Each point has its own clock, restarted whenever the point changes hands.
void domAwardScore(int elapsed = 0)
{
    int share = cDomScoreScale / gDomNumPoints;
    int team = -1;
    int clock = 0;
    int interval = 0;
    for (pt = 0; < gDomNumPoints)
    {
        team = xsArrayGetInt(gDomPointOwnerTeam, pt);
        clock = xsArrayGetInt(gDomPointScoreClock, pt);
        if (team != xsArrayGetInt(gDomPointScoreTeam, pt))
        {
            xsArraySetInt(gDomPointScoreTeam, pt, team);
            clock = 0;
        }
        if (team >= 1)
        {
            clock = clock + elapsed;
            interval = domTeamScoreInterval(team);
            while (clock >= interval)
            {
                xsArraySetInt(gDomTeamScore, team, xsArrayGetInt(gDomTeamScore, team) + share);
                clock = clock - interval;
            }
        }
        xsArraySetInt(gDomPointScoreClock, pt, clock);
    }
}

int domFindWinner()
{
    int target = cDomScoreToWin * cDomScoreScale;
    int winner = -1;
    int best = 0;
    int score = 0;
    for (t = 1; <= gDomNumPlayers)
    {
        if (xsArrayGetInt(gDomPlayerTeam, t) == t)
        {
            score = xsArrayGetInt(gDomTeamScore, t);
            if ((score >= target) && (score > best))
            {
                winner = t;
                best = score;
            }
        }
    }
    return (winner);
}

void domEndGame(int winner = 0)
{
    gDomGameOver = true;
    for (p = 1; <= gDomNumPlayers)
    {
        if ((xsArrayGetInt(gDomPlayerTeam, p) != winner) && (xsGetPlayerInGame(p) == true))
        {
            xsDeclareVictory(p, false);
        }
    }
    for (q = 1; <= gDomNumPlayers)
    {
        if ((xsArrayGetInt(gDomPlayerTeam, q) == winner) && (xsGetPlayerInGame(q) == true))
        {
            xsDeclareVictory(q, true);
        }
    }
}

int domTimerScore(int playerId = 0)
{
    if (xsArrayGetBool(gDomPlayerActive, playerId) == false)
    {
        return (-2);
    }
    return (xsArrayGetInt(gDomTeamScore, xsArrayGetInt(gDomPlayerTeam, playerId)) / cDomScoreScale);
}

void domClearTimers()
{
    for (p = 1; <= gDomNumPlayers)
    {
        xsClearTimer(p - 1, -1);
    }
}

void domShowTeamTimers(int team = 0)
{
    for (q = 1; <= gDomNumPlayers)
    {
        if (xsArrayGetInt(gDomPlayerTeam, q) == team)
        {
            xsArraySetInt(gDomPlayerTimerScore, q, domTimerScore(q));
            if (domTimerScore(q) >= 0)
            {
                xsDisplayTimer(q - 1, xsGetPlayerColorTag(q) + domPlayerName(q) + " " + domTimerScore(q) + "/" + cDomScoreToWin, cDomTimerDuration, cTimerUnitSeconds, true, -1);
            }
        }
    }
}

// Re-sending a timer id that is still shown neither updates its text nor replaces it, and the side list keeps
// creation order, so on any change every timer is cleared and recreated, highest team score first (ties keep team
// order). Only a leading colour tag works.
void domRefreshTimers()
{
    bool changed = false;
    int bestTeam = -1;
    int bestScore = -1;
    for (p = 1; <= gDomNumPlayers)
    {
        if (domTimerScore(p) != xsArrayGetInt(gDomPlayerTimerScore, p))
        {
            changed = true;
        }
    }
    if (changed == false)
    {
        return;
    }
    domClearTimers();
    for (t = 1; <= gDomNumPlayers)
    {
        xsArraySetBool(gDomTimerTeamShown, t, false);
    }
    for (rank = 0; < gDomNumTeams)
    {
        bestTeam = -1;
        bestScore = -1;
        for (t = 1; <= gDomNumPlayers)
        {
            if ((xsArrayGetInt(gDomPlayerTeam, t) == t) && (xsArrayGetBool(gDomTimerTeamShown, t) == false))
            {
                if (xsArrayGetInt(gDomTeamScore, t) > bestScore)
                {
                    bestTeam = t;
                    bestScore = xsArrayGetInt(gDomTeamScore, t);
                }
            }
        }
        if (bestTeam > 0)
        {
            xsArraySetBool(gDomTimerTeamShown, bestTeam, true);
            domShowTeamTimers(bestTeam);
        }
    }
}

void main()
{
    gDomNumPlayers = xsGetNumPlayers();
    gDomUnitScratch = xsArrayCreateInt(1, -1, "domUnitScratch");
    gDomTaskUnits = xsArrayCreateInt(1, -1, "domTaskUnits");
    gDomPlayerTeam = xsArrayCreateInt(cDomSlots, 0, "domPlayerTeam");
    gDomPlayerKing = xsArrayCreateInt(cDomSlots, -1, "domPlayerKing");
    gDomPlayerActive = xsArrayCreateBool(cDomSlots, false, "domPlayerActive");
    gDomTeamScore = xsArrayCreateInt(cDomSlots, 0, "domTeamScore");
    gDomPointX = xsArrayCreateFloat(cDomMaxPoints, 0.0, "domPointX");
    gDomPointY = xsArrayCreateFloat(cDomMaxPoints, 0.0, "domPointY");
    gDomPointFlag = xsArrayCreateInt(cDomMaxPoints, -1, "domPointFlag");
    gDomPointTorches = xsArrayCreateInt(cDomMaxPoints * cDomTorchCount, -1, "domPointTorches");
    gDomPointOwnerTeam = xsArrayCreateInt(cDomMaxPoints, -1, "domPointOwnerTeam");
    gDomPointOwnerPlayer = xsArrayCreateInt(cDomMaxPoints, 0, "domPointOwnerPlayer");
    gDomPointProgressTeam = xsArrayCreateInt(cDomMaxPoints, -1, "domPointProgressTeam");
    gDomPointProgressPlayer = xsArrayCreateInt(cDomMaxPoints, 0, "domPointProgressPlayer");
    gDomPointProgress = xsArrayCreateInt(cDomMaxPoints, 0, "domPointProgress");
    gDomPointTeamUnits = xsArrayCreateInt(cDomMaxPoints * cDomSlots, 0, "domPointTeamUnits");
    gDomPointPlayerUnits = xsArrayCreateInt(cDomMaxPoints * cDomSlots, 0, "domPointPlayerUnits");
    gDomTimerTeamShown = xsArrayCreateBool(cDomSlots, false, "domTimerTeamShown");
    gDomPlayerTimerScore = xsArrayCreateInt(cDomSlots, -1, "domPlayerTimerScore");
    gDomExcludedUnits = xsArrayCreateInt(16, -1, "domExcludedUnits");
    gDomResourceX = xsArrayCreateFloat(64, 0.0, "domResourceX");
    gDomResourceY = xsArrayCreateFloat(64, 0.0, "domResourceY");
    gDomObstacleId = xsArrayCreateInt(1024, -1, "domObstacleId");
    gDomObstacleX = xsArrayCreateFloat(1024, 0.0, "domObstacleX");
    gDomObstacleY = xsArrayCreateFloat(1024, 0.0, "domObstacleY");
    gDomPointScoreClock = xsArrayCreateInt(cDomMaxPoints, 0, "domPointScoreClock");
    gDomPointScoreTeam = xsArrayCreateInt(cDomMaxPoints, -1, "domPointScoreTeam");

    domSetupClassLists();
    domSetupTeams();
    domCollectObstacles();
    domSetupCapturePoints();
    domSetupPlayers();
    domExcludeStartingUnits();

    gDomStartGameTime = xsGetGameTime();
    gDomLastGameTime = gDomStartGameTime;
    xsEnableRule("domUpdate");
}

rule domUpdate
inactive
minInterval 1
maxInterval 1
priority 100
{
    int now = xsGetGameTime();
    int elapsed = 0;
    int winner = -1;

    // If game time never advances inside the script, fall back to counting one second per rule run.
    if (now > gDomLastGameTime)
    {
        elapsed = now - gDomLastGameTime;
        gDomLastGameTime = now;
    }
    else if (gDomLastGameTime == gDomStartGameTime)
    {
        gDomStaleTicks++;
        if (gDomStaleTicks >= 10)
        {
            gDomTickClock = true;
        }
    }
    if (gDomTickClock == true)
    {
        elapsed = 1;
    }
    gDomClock = gDomClock + elapsed;

    if (gDomGameOver == false)
    {
        domCheckKings();
    }
    if (gDomGameOver == false)
    {
        // Civilization bonuses can spawn starting units just after main(); nothing can be trained this early.
        if (gDomClock <= 2)
        {
            domExcludeStartingUnits();
        }
        domCountUnits();
        for (pt = 0; < gDomNumPoints)
        {
            domValidateOwner(pt);
            domUpdatePoint(pt, elapsed);
            domSyncMarkers(pt);
        }
        domAwardScore(elapsed);
        winner = domFindWinner();
        if (winner > 0)
        {
            domEndGame(winner);
        }
    }
    if (gDomGameOver == false)
    {
        domRefreshTimers();
    }
    else
    {
        domClearTimers();
        xsDisableSelf();
    }
}
