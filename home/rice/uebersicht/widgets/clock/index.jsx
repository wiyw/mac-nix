// Big pixel clock - Tokyo Night, bottom centre.

export const refreshFrequency = 1000;

export const className = `
  left: 50%;
  bottom: 56px;
  transform: translateX(-50%);
  z-index: 1;
  text-align: center;
  font-family: 'Silkscreen', monospace;
  color: #c0caf5;
  .time {
    font-size: 42px;
    letter-spacing: 4px;
    color: #7aa2f7;
    text-shadow: 0 0 12px rgba(122, 162, 247, 0.35);
  }
  .date {
    font-size: 11px;
    letter-spacing: 2px;
    color: #a9b1d6;
    margin-top: 4px;
    text-transform: uppercase;
  }
`;

export const render = () => {
  const now = new Date();
  const hh = String(now.getHours()).padStart(2, "0");
  const mm = String(now.getMinutes()).padStart(2, "0");
  const date = now.toLocaleDateString("en-US", { weekday: "long", month: "long", day: "numeric" });
  return (
    <div>
      <div className="time">{hh}:{mm}</div>
      <div className="date">{date}</div>
    </div>
  );
};
