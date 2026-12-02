
// ROYAL GOLD AI - Dashboard Controls

let botEnabled = false;
let selectedMode = "signals";

const balance = 5605.42;

// Trading mode buttons
const modeButtons = document.querySelectorAll(".mode");
const modeInfo = document.getElementById("modeInfo");

modeButtons.forEach(button => {
  button.addEventListener("click", () => {
    modeButtons.forEach(item => item.classList.remove("active"));

    button.classList.add("active");
    selectedMode = button.dataset.mode;

    if (selectedMode === "signals") {
      modeInfo.textContent = "Signals mode selected. No trades will be placed.";
    } else if (selectedMode === "semi") {
      modeInfo.textContent = "Semi Auto selected. Backend connection is required.";
    } else {
      modeInfo.textContent = "Full Auto selected. Live execution is not connected.";
    }
  });
});

// Risk calculator
const calculateBtn = document.getElementById("calculateBtn");

calculateBtn.addEventListener("click", () => {
  const riskInput = Number(document.getElementById("risk").value);
  const stopLoss = Number(document.getElementById("stopLoss").value);
  const takeProfit = Number(document.getElementById("takeProfit").value);
  const result = document.getElementById("riskResult");

  if (
    !Number.isFinite(riskInput) ||
    !Number.isFinite(stopLoss) ||
    !Number.isFinite(takeProfit) ||
    riskInput <= 0 ||
    riskInput > 1 ||
    stopLoss <= 0 ||
    takeProfit <= 0
  ) {
    result.textContent = "Invalid values. Risk must be above 0 and no more than 1%.";
    return;
  }

  const riskMoney = balance * (riskInput / 100);
  const rewardMoney = riskMoney * (takeProfit / stopLoss);
  const ratio = takeProfit / stopLoss;

  result.innerHTML = `
    Account Balance: $${balance.toFixed(2)}<br>
    Risk: ${riskInput}%<br>
    Maximum planned loss: $${riskMoney.toFixed(2)}<br>
    Potential reward at these distances: $${rewardMoney.toFixed(2)}<br>
    Risk Reward: 1 : ${ratio.toFixed(2)}<br>
    <small>Illustrative calculation only. Actual lot size needs broker contract details.</small>
  `;
});

// Bot dashboard button
const botBtn = document.getElementById("botBtn");
const botStatus = document.getElementById("botStatus");

botBtn.addEventListener("click", () => {
  botEnabled = !botEnabled;

  if (botEnabled) {
    botBtn.textContent = "Disable Demo Bot";
    botStatus.textContent =
      "Dashboard control is ON. No MT5 trades are being placed.";
  } else {
    botBtn.textContent = "Enable Demo Bot";
    botStatus.textContent =
      "Bot is OFF. No trading activity.";
  }
});

// Initial dashboard values
document.getElementById("balance").textContent =
  "$" + balance.toLocaleString("en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  });

document.getElementById("profit").textContent = "$0.00";
document.getElementById("openTrades").textContent = "0";
document.getElementById("winRate").textContent = "0%";

console.log("Royal Gold AI dashboard loaded.");
