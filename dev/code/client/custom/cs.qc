// cs.qc - CSQC entry points and HUD orchestration (FTE)
#pragma target fte

void(vector virtsize, float showscores) HUD_Draw;
void() Subtitles_Init;
void() Subtitles_Clear;
void(vector virtsize) Subtitles_Draw;

// FTEQW skeletal/IQM fields & builtins
float(float modidx, float framenum) frameduration = #277;
.float frame1time;
.float frame2;
.float lerpfrac;
.float() predraw;

const float OGRE_POSES = 147;
float PREDRAW_NEXT = 1;

.float ogre_pose;
float cl_lean_dir;
float cl_lean_amount;

void(float apilevel, string enginename, float engineversion) CSQC_Init =
{
    Subtitles_Init();
    registercommand("+leanleft");
    registercommand("-leanleft");
    registercommand("+leanright");
    registercommand("-leanright");
};

float(string cmd) CSQC_ConsoleCommand =
{
    tokenize(cmd);
    string c = argv(0);

    if (c == "+leanleft")
    {
        cl_lean_dir = -1;
        localcmd("impulse 22\n");
        return TRUE;
    }
    if (c == "-leanleft")
    {
        if (cl_lean_dir < 0)
            cl_lean_dir = 0;
        localcmd("impulse 23\n");
        return TRUE;
    }
    if (c == "+leanright")
    {
        cl_lean_dir = 1;
        localcmd("impulse 24\n");
        return TRUE;
    }
    if (c == "-leanright")
    {
        if (cl_lean_dir > 0)
            cl_lean_dir = 0;
        localcmd("impulse 25\n");
        return TRUE;
    }
    return FALSE;
};

void(vector virtsize, float showscores) CSQC_DrawHud =
{
    HUD_Draw(virtsize, showscores);
    Subtitles_Draw(virtsize);
};

void() CSQC_Shutdown =
{
    Subtitles_Clear();
};

void() CSQC_Input_Frame = {};

float() Ogre_Predraw =
{
    local float dur;

    if (self.model == "progs/ogre.iqm")
    {
        if (self.frame >= 11)
        {
            addentity(self);
            return PREDRAW_NEXT;
        }

        dur = frameduration(self.modelindex, 0);
        if (dur <= 0)
            dur = 14.7;

        if (self.ogre_pose > 0)
        {
            self.frame = 0;
            self.frame2 = 0;
            self.lerpfrac = 0;
            self.frame1time = (self.ogre_pose * dur) / OGRE_POSES;
        }
    }

    addentity(self);
    return PREDRAW_NEXT;
};

// FTEQW's actual per-frame view rendering entry point
void(float width, float height, float menushown) CSQC_UpdateView =
{
    clearscene();

    // Smoothly lerp cl_lean_amount toward cl_lean_dir (-1, 0, or 1)
    float step = LEAN_SPEED * clframetime;
    if (cl_lean_amount < cl_lean_dir)
        cl_lean_amount = min(cl_lean_dir, cl_lean_amount + step);
    else if (cl_lean_amount > cl_lean_dir)
        cl_lean_amount = max(cl_lean_dir, cl_lean_amount - step);

    vector view_org = getproperty(VF_ORIGIN);
    vector view_ang = getproperty(VF_ANGLES);

    // Offset camera sideways with wall trace + apply roll tilt
    if (cl_lean_amount != 0)
    {
        vector lean_vec = CalcLeanOffset(view_org - '0 0 22', view_ang, cl_lean_amount);
        view_org += lean_vec;
        view_ang_z += cl_lean_amount * LEAN_MAX_ROLL;
    }

    setproperty(VF_ORIGIN, view_org);
    setproperty(VF_ANGLES, view_ang);

    // Attach Ogre_Predraw to any ogre entities before adding scene entities
    local entity e = nextent(world);
    while (e)
    {
        if (e.model == "progs/ogre.iqm")
            e.predraw = Ogre_Predraw;
        e = nextent(e);
    }

    addentities(MASK_ENGINE | MASK_VIEWMODEL);
    renderscene();

    // Draw HUD & subtitles on top of the 3D scene
    CSQC_DrawHud([width, height, 0], FALSE);
};
