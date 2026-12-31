// client/custom/hud.qc - From-scratch Simple CSQC HUD for vkQuake

void(vector pos, vector size, float val, float max_val, vector color) HUD_DrawBar =
{
    float pct = 0;
    if (max_val > 0)
        pct = bound(0, val / max_val, 1);

    // Dark background box
    drawfill(pos, size, '0.05 0.05 0.05', 0.7, 0);

    // Filled foreground bar
    if (pct > 0)
    {
        vector fill_size = '0 0 0';
        fill_size_x = size_x * pct;
        fill_size_y = size_y;
        drawfill(pos, fill_size, color, 0.9, 0);
    }
};

void(vector virtsize, float showscores) HUD_Draw =
{

    float hp = floor(getstatf(STAT_HEALTH));
    if (hp <= 0 || showscores)
        return;

    float armor = floor(getstatf(STAT_ARMOR));
    float ammo  = floor(getstatf(STAT_AMMO));

    vector bar_sz = '140 18 0';

    // Armor bar + text (bottom-left)
    vector arm_pos = '24 0 0';
    arm_pos_y = virtsize_y - 76;
    HUD_DrawBar(arm_pos, bar_sz, armor, 100, '0.2 0.6 1.0');
    drawstring(arm_pos + '6 5 0', sprintf("ARMOR %.0f", armor), '8 8 0', '1 1 1', 1, 0);

    // Health bar + text (bottom-left)
    vector hp_pos = '24 0 0';
    hp_pos_y = virtsize_y - 48;
    HUD_DrawBar(hp_pos, bar_sz, hp, 100, '0.85 0.15 0.15');
    drawstring(hp_pos + '6 5 0', sprintf("HP    %.0f", hp), '8 8 0', '1 1 1', 1, 0);

    // Ammo box + text (bottom-right)
    vector ammo_pos = '0 0 0';
    ammo_pos_x = virtsize_x - 140;
    ammo_pos_y = virtsize_y - 48;
    drawfill(ammo_pos, '116 24 0', '0.05 0.05 0.05', 0.7, 0);
    drawstring(ammo_pos + '8 8 0', sprintf("AMMO %.0f", ammo), '8 8 0', '1 0.85 0.2', 1, 0);

    // Center crosshair
    vector center = '0 0 0';
    center_x = virtsize_x * 0.5;
    center_y = virtsize_y * 0.5;
    drawfill(center - '6 1 0', '12 2 0', '1 1 1', 0.85, 0);
    drawfill(center - '1 6 0', '2 12 0', '1 1 1', 0.85, 0);
};
