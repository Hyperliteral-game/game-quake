.string message2;
.string message3;
.float  dialogue_step;

void(entity client, float secs) Dialogue_SetCentertime =
{
    if (!client)
        return;

    stuffcmd(client, "scr_centertime ");
    stuffcmd(client, ftos(secs));
    stuffcmd(client, "\n");
};

void(entity client, string speaker, string line, float duration) Dialogue_Show =
{
    if (!client)
        return;

    if (line == "")
    {
        centerprint(client, "");
        ClearSubtitle(client);
        return;
    }

    if (speaker != "")
        centerprint2(client, speaker, line);
    else
        centerprint(client, line);

    SendSubtitle(client, speaker, line, duration);
};

void() dialogue_think =
{
    local entity oself;
    local float  hold_time;

    hold_time = self.wait + 1.0;

    if (self.dialogue_step == 1)
    {
        if (self.message2 != "")
        {
            Dialogue_SetCentertime(self.enemy, hold_time);
            Dialogue_Show(self.enemy, self.netname, self.message2, self.wait);
            self.dialogue_step = 2;
            self.nextthink = time + self.wait;
            return;
        }
    }
    else if (self.dialogue_step == 2)
    {
        if (self.message3 != "")
        {
            Dialogue_SetCentertime(self.enemy, hold_time);
            Dialogue_Show(self.enemy, self.netname, self.message3, self.wait);
            self.dialogue_step = 3;
            self.nextthink = time + self.wait;
            return;
        }
    }

    // Done talking: clear text and fire any linked target (doors, relays, etc.)
    centerprint(self.enemy, "");
    ClearSubtitle(self.enemy);

    oself = self;
    activator = self.enemy;
    SUB_UseTargets();
    self = oself;

    // Remove if spawnflag 1 ("One-shot") isn't disabled, otherwise reset
    if (!(self.spawnflags & 1))
        remove(self);
    else
        self.dialogue_step = 0;
};

void() dialogue_touch =
{
    local float hold_time;

    // Only trigger for players, and don't restart if already playing
    if (other.classname != "player")
        return;
    if (self.dialogue_step > 0)
        return;

    self.enemy = other; // Remember which player triggered it
    self.dialogue_step = 1;

    // Keep centerprint alive slightly past wait so lines don't blink out mid-beat
    hold_time = self.wait + 1.0;
    Dialogue_SetCentertime(other, hold_time);

    // Play optional voice/radio sound
    if (self.noise != "")
        sound(other, CHAN_VOICE, self.noise, 1, ATTN_NONE);

    // Show first line immediately
    Dialogue_Show(other, self.netname, self.message, self.wait);

    // Schedule next line
    self.think = dialogue_think;
    self.nextthink = time + self.wait;
};

/*QUAKED trigger_dialogue (.5 .5 .5) ? REPEAT
Triggers a sequential Half-Life style dialogue using centerprint + CSQC subtitles.
"netname"   : Optional speaker prefix (e.g. "GUARD")
"message"   : Line 1 of dialogue
"message2"  : Line 2 of dialogue (optional)
"message3"  : Line 3 of dialogue (optional)
"wait"      : Seconds between each line (default 3.5)
"noise"     : Optional sound file path (e.g. "misc/talk.wav")
"target"    : Entity to trigger AFTER the last line finishes
*/
void() trigger_dialogue =
{
    InitTrigger();

    if (!self.wait)
        self.wait = 3.5;

    if (self.noise != "")
        precache_sound(self.noise);

    self.touch = dialogue_touch;
};