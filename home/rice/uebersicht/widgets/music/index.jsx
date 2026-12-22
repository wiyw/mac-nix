// Now playing - Tokyo Night pixel card with a progress bar. Refreshes every 2s.

export const command = `nowplaying-cli get title artist album duration elapsedTime playbackRate 2>/dev/null`;

export const refreshFrequency = 2000;

export const className = `
  left: 24px;
  top: 48px;
  width: 220px;
  z-index: 1;
  padding: 10px 14px;
  font-family: 'Silkscreen', monospace;
  color: #c0caf5;
  background: rgba(22, 22, 30, 0.78);
  border: 1px solid rgba(187, 154, 247, 0.3);
  border-radius: 8px;
  .title {
    color: #7dcfff;
    font-size: 10px;
    letter-spacing: 2px;
    margin-bottom: 8px;
    display: flex;
    justify-content: space-between;
  }
  .state {
    color: #9ece6a;
  }
  .paused {
    color: #e0af68;
  }
  .track {
    color: #c0caf5;
    font-size: 11px;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .artist {
    color: #bb9af7;
    font-size: 10px;
    margin-top: 2px;
  }
  .album {
    color: #a9b1d6;
    font-size: 9px;
    margin-top: 2px;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .bar {
    height: 6px;
    margin-top: 8px;
    border-radius: 3px;
    background: #414868;
    overflow: hidden;
  }
  .fill {
    height: 100%;
    border-radius: 3px;
    background: #7aa2f7;
  }
`;

const clean = (v) => (!v || v === "null" ? "" : v);

export const render = ({ output }) => {
  const [title, artist, album, duration, elapsed, rate] = (output || "").split("\n");
  const d = parseFloat(duration);
  const e = parseFloat(elapsed);
  const pct = d > 0 && e >= 0 ? Math.min(100, (e / d) * 100) : 0;
  const playing = rate === "1";

  return (
    <div>
      <div className="title">
        <span>NOW PLAYING</span>
        <span className={playing ? "state" : "paused"}>{playing ? "> " : "||"}</span>
      </div>
      <div className="track">{clean(title) || "silence"}</div>
      <div className="artist">{clean(artist)}</div>
      <div className="album">{clean(album)}</div>
      <div className="bar">
        <div className="fill" style={{ width: pct + "%" }} />
      </div>
    </div>
  );
};
