const $ = (id) => document.getElementById(id);
const MAT = { drywall: 1.35, wood: 1.15, plaster: 0.9, tile: 0.6 };

function compute() {
  const hrs = Math.max(0, Math.min(240, Number($("hrs").value) || 0));
  const rh = Math.max(15, Math.min(100, Number($("rh").value) || 50));
  const tempF = Math.max(40, Math.min(105, Number($("temp").value) || 72));
  const mat = $("mat").value;
  const drying = $("drying").checked;

  const tc = (tempF - 32) * 5 / 9;
  const alpha = (17.27 * tc) / (237.7 + tc) + Math.log(rh / 100);
  const dewF = Number((((237.7 * alpha) / (17.27 - alpha)) * 9 / 5 + 32).toFixed(1));

  const timePts = Math.min(45, (hrs / 48) * 38);
  const rhPts = rh <= 50 ? 4 : Math.min(35, (rh - 50) * 0.85);
  const tempPts = tempF >= 68 && tempF <= 86 ? 14 : tempF >= 55 ? 8 : 3;
  const score = Math.max(5, Math.min(100, Math.round((timePts + rhPts + tempPts) * (MAT[mat] || 1) * (drying ? 0.78 : 1))));

  const tier = score >= 75 ? "Critical" : score >= 50 ? "High" : score >= 28 ? "Moderate" : "Low";
  const color = score >= 75 ? "#b91c1c" : score >= 50 ? "#d97706" : score >= 28 ? "#0369a1" : "#15803d";
  const rem = Math.max(0, Number((48 - hrs).toFixed(1)));
  const target = rh > 65 ? 45 : 50;

  $("card").style.borderColor = color;
  $("oTier").textContent = tier + " Risk";
  $("oTier").style.color = color;
  $("oScore").textContent = score + " / 100";
  $("oScore").style.color = color;
  $("oBar").style.width = score + "%";
  $("oBar").style.background = color;
  $("oDew").textContent = dewF + "°F";
  $("oWin").textContent = rem > 0 ? rem + "h left" : "Elapsed";
  $("oTarget").textContent = "<" + target + "%";

  const steps = [];
  steps.push(rem > 0 ? `EPA 24–48h window: ~${rem} hours left to dry wet assemblies.` : "Past the 48h EPA drying window — inspect concealed cavities behind baseboards and pad.");
  steps.push(`Run dehumidifiers to bring indoor RH below ${target}% and maintain steady airflow.`);
  if (mat === "drywall") steps.push("Porous drywall and carpet pad retain water; check moisture readings before salvaging.");
  if (dewF >= tempF - 5) steps.push(`Condensation risk elevated (dew point ${dewF}°F near room temp).`);
  const stepList = $("oSteps");
  stepList.replaceChildren(...steps.map((s) => {
    const li = document.createElement("li");
    li.textContent = s;
    return li;
  }));

  return `Mold Growth Risk: ${score}/100 (${tier}) | Dew Point: ${dewF}°F | 48h Window: ${rem}h left | Target RH: <${target}%`;
}

document.querySelectorAll("input,select").forEach((el) => el.addEventListener("input", compute));
document.querySelectorAll(".presets button").forEach((btn) => {
  btn.addEventListener("click", () => {
    const [h, t, r, m, d] = btn.dataset.p.split(",");
    $("hrs").value = h; $("temp").value = t; $("rh").value = r; $("mat").value = m; $("drying").checked = d === "1";
    compute();
  });
});
$("copyBtn").addEventListener("click", async () => {
  try { await navigator.clipboard.writeText(compute()); $("copyBtn").textContent = "Copied!"; setTimeout(() => ($("copyBtn").textContent = "Copy Assessment Summary"), 1500); } catch {}
});
compute();
