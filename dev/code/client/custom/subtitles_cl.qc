// client/custom/subtitles_cl.qc - Half-Life 2 style bottom-screen subtitles (FTE)

string sub_speaker;
string sub_text;
float  sub_end_time;

void() Subtitles_Init =
{
    registercvar("sub_speaker", "");
    registercvar("sub_text", "");
    registercvar("sub_dur", "0");
    registercvar("sub_seq", "0");
};

void() Subtitles_Clear =
{
    if (sub_speaker != "")
        strunzone(sub_speaker);
    if (sub_text != "")
        strunzone(sub_text);

    sub_speaker = "";
    sub_text = "";
    sub_end_time = 0;
};

void() Subtitles_Update =
{
    if (cvar("sub_seq") == 1)
    {
        Subtitles_Clear();
        sub_speaker  = strzone(cvar_string("sub_speaker"));
        sub_text     = strzone(cvar_string("sub_text"));
        sub_end_time = time + cvar("sub_dur");
        localcmd("sub_seq 0\n");
    }
};

void(vector virtsize) Subtitles_Draw =
{
    Subtitles_Update();

    if (sub_text == "" || time >= sub_end_time)
        return;

    float time_left = sub_end_time - time;
    float alpha = (time_left < 0.4) ? (time_left / 0.4) : 1.0;

    vector font_size = '8 8 0';
    string full_line = (sub_speaker != "")
        ? strcat(sub_speaker, ": ", sub_text)
        : sub_text;

    float text_w = stringwidth(full_line, TRUE, font_size);
    float pad_x  = 10;
    float pad_y  = 5;
    float box_w  = text_w + (pad_x * 2);
    float box_h  = font_size_y + (pad_y * 2);

    vector box_pos = '0 0 0';
    box_pos_x = (virtsize_x - box_w) * 0.5;
    box_pos_y = virtsize_y - 104;

    vector box_sz = '0 0 0';
    box_sz_x = box_w;
    box_sz_y = box_h;

    drawfill(box_pos, box_sz, '0 0 0', 0.65 * alpha, 0);

    vector cursor = '0 0 0';
    cursor_x = box_pos_x + pad_x;
    cursor_y = box_pos_y + pad_y;

    if (sub_speaker != "")
    {
        string spk = strcat(sub_speaker, ": ");
        drawstring(cursor, spk, font_size, '1.0 0.72 0.2', alpha, 0);
        cursor_x = cursor_x + stringwidth(spk, TRUE, font_size);
    }

    drawstring(cursor, sub_text, font_size, '1 1 1', alpha, 0);
};