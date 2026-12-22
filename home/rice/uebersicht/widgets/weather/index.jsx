// Weather - Tokyo Night pixel panel. Refreshes every 15 minutes.

export const command = `curl -fsS --max-time 5 'https://wttr.in/?format=%t|%C|%l' 2>/dev/null`;

export const refreshFrequency = 900000;

export const className = `
  right: 24px;
  top: 48px;
  width: 160px;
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
  }
  .big {
    color: #e0af68;
    font-size: 20px;
    margin-bottom: 4px;
  }
  .cond {
    color: #c0caf5;
    font-size: 10px;
  }
  .loc {
    color: #a9b1d6;
    font-size: 9px;
    margin-top: 4px;
  }
`;

export const render = ({ output }) => {
  const [temp, cond, loc] = (output || "").trim().split("|");
  return (
    <div>
      <div className="title">WEATHER</div>
      <div className="big">{temp || "--"}</div>
      <div className="cond">{cond || "offline"}</div>
      <div className="loc">{loc || ""}</div>
    </div>
  );
};
