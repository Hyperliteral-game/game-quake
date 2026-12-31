// server/custom/subtitles_sv.qc - Push subtitle state to vkQuake CSQC (no strcat)

void(entity client, string speaker, string text, float duration) SendSubtitle =
{
    if (!client)
        return;

    stuffcmd(client, "sub_speaker \"");
    stuffcmd(client, speaker);
    stuffcmd(client, "\"\n");

    stuffcmd(client, "sub_text \"");
    stuffcmd(client, text);
    stuffcmd(client, "\"\n");

    stuffcmd(client, "sub_dur \"");
    stuffcmd(client, ftos(duration));
    stuffcmd(client, "\"\n");

    stuffcmd(client, "sub_seq 1\n");
};

void(entity client) ClearSubtitle =
{
    if (!client)
        return;

    stuffcmd(client, "sub_text \"\"\n");
    stuffcmd(client, "sub_dur \"0\"\n");
    stuffcmd(client, "sub_seq 0\n");
};