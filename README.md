### Components
- M3U8 parser - m3u2ffmpeg.cmd (has basic VLC support);
- M3U8 browser - browse.cmd (browse M3U8 files from a folder and its sub-folders (ez: `browse.cmd %USERPROFILE%\Videos` - it launches the M3U8 parser for selected file);
- recorder (record.cmd - using this directly is considered advanced, it's usually invoked by M3U8 parser);
- single file mode record splitter - spllitrec.cmd (split into a new record if too long or if custom duration or file size limit is set, see config.cmd);
- ffmpeg restart loop - loop.cmd (used in single file mode to restart ffmpeg input to stdout instance if it quits due to error);
- configuration file - cconfig.cmd (if created by user it can change records output folders and duration / file size limit per recorded file).
