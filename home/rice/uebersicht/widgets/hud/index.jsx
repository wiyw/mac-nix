// Deep Space HUD - a small pixel panel with live system stats.
// Übersicht widget. Refreshes the shell command every 5 seconds.

export const command = `
cpu=$(ps -A -o %cpu= | awk -v n=$(sysctl -n hw.ncpu) '{s+=$1} END {printf "%d", s/n}')
free=$(memory_pressure 2>/dev/null | sed -n 's/.*free percentage: \\([0-9]*\\)%.*/\\1/p')
mem=$((100 - \${free:-0}))
bat=$(pmset -g batt | grep -oE '[0-9]+%' | head -1)
disk=$(df -h / | awk 'NR==2 {print $4}')
up=$(uptime | awk -F'up ' '{print $2}' | cut -d, -f1 | tr -d ' ')
printf 'cpu:%s mem:%s bat:%s disk:%s up:%s' "$cpu" "$mem" "$bat" "$disk" "$up"
`;

export const refreshFrequency = 5000;

export const className = `
  left: 24px;
  bottom: 56px;
  width: 150px;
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
  .row {
    display: flex;
    justify-content: space-between;
    font-size: 10px;
    line-height: 1.6;
  }
  .k {
    color: #a9b1d6;
    text-transform: uppercase;
  }
  .v {
    color: #9ece6a;
  }
`;

export const render = ({ output }) => {
  const rows = (output || "").trim().split(/\s+/).filter(Boolean);
  return (
    <div>
      <div className="title">DEEP SPACE</div>
      {rows.map((r, i) => {
        const [k, v] = r.split(":");
        return (
          <div className="row" key={i}>
            <span className="k">{k}</span>
            <span className="v">{v}</span>
          </div>
        );
      })}
    </div>
  );
};
