// shared/lean.qc - Shared leaning constants & wall-check math

//Impulse numbers
#define IMP_LEANLEFT_ON   22
#define IMP_LEANLEFT_OFF  23
#define IMP_LEANRIGHT_ON  24
#define IMP_LEANRIGHT_OFF 25

#define LEAN_MAX_DIST     20   // Max horizontal camera/hitbox shift in Quake units
#define LEAN_MAX_ROLL     15   // Camera & third-person MDL tilt angle in degrees
#define LEAN_SPEED        8.0  // Interpolation speed

void(vector v1, vector min, vector max, vector v2, float nomonsters, entity forent) tracebox = #90;
float(float a, float b) min = #94;
float(float a, float b) max = #95;

vector(vector org, vector ang, float target_lean) CalcLeanOffset =
{
    if (target_lean == 0)
        return '0 0 0';

    ang_x = 0;
    ang_z = 0;
    makevectors(ang);

    vector right_dir = v_right * (target_lean * LEAN_MAX_DIST);
    vector eye_pos = org + '0 0 22';

    tracebox(eye_pos, '-6 -6 -6', '6 6 6', eye_pos + right_dir, TRUE, world);
    
    return right_dir * trace_fraction;
};
