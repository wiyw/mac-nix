// Pixel calendar - Tokyo Night panel with the current month.

export const refreshFrequency = 60000;

export const className = `
  right: 24px;
  bottom: 56px;
  width: 210px;
  z-index: 1;
  padding: 12px 14px;
  font-family: 'Silkscreen', monospace;
  color: #c0caf5;
  background: rgba(22, 22, 30, 0.78);
  border: 1px solid rgba(187, 154, 247, 0.3);
  border-radius: 8px;
  .month {
    color: #7dcfff;
    font-size: 11px;
    letter-spacing: 2px;
    margin-bottom: 8px;
    text-transform: uppercase;
  }
  .grid {
    display: grid;
    grid-template-columns: repeat(7, 1fr);
    gap: 2px;
    font-size: 10px;
  }
  .dow {
    color: #a9b1d6;
    text-align: center;
  }
  .day {
    text-align: center;
    padding: 2px 0;
    border-radius: 3px;
  }
  .today {
    background: #7aa2f7;
    color: #16161e;
  }
`;

export const render = () => {
  const now = new Date();
  const year = now.getFullYear();
  const month = now.getMonth();
  const first = new Date(year, month, 1);
  const days = new Date(year, month + 1, 0).getDate();
  const monthName = first.toLocaleString("en-US", { month: "long" });

  const cells = [];
  for (let i = 0; i < first.getDay(); i++) cells.push(null);
  for (let d = 1; d <= days; d++) cells.push(d);

  return (
    <div>
      <div className="month">{monthName} {year}</div>
      <div className="grid">
        {["S", "M", "T", "W", "T", "F", "S"].map((d, i) => (
          <div className="dow" key={"dow" + i}>{d}</div>
        ))}
        {cells.map((d, i) => (
          <div className={"day" + (d === now.getDate() ? " today" : "")} key={"day" + i}>
            {d === null ? "" : d}
          </div>
        ))}
      </div>
    </div>
  );
};
