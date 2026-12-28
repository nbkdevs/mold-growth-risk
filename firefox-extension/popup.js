function calcMoldRisk({ hoursWet, tempF, rh, material, airflow }) {
  const tempC = (tempF - 32) * (5 / 9);
  const a = 17.27, b = 237.7;
  const gamma = (a * tempC) / (b + tempC) + Math.log(Math.max(1, rh) / 100);
  const dewPointF = ((b * gamma) / (a - gamma)) * (9 / 5) + 32;
  const matW = { drywall: 1.3, carpet: 1.35, wood: 1.0, concrete: 0.65 }[material] || 1.0;
  const airW = { none: 1.25, fans: 0.9, dehumidifier: 0.7 }[airflow] || 1.0;
  const timeScore = Math.min(45, (hoursWet / 48) * 38);
  const rhScore = rh >= 60 ? Math.min(35, (rh - 55) * 0.9) : Math.max(0, (rh - 40) * 0.25);
  const tempScore = (tempF >= 65 && tempF <= 90) ? 15 : (tempF >= 50 ? 8 : 3);
  const score = Math.max(0, Math.min(100, Math.round((timeScore + rhScore + tempScore) * matW * airW)));
  const remainingWindowHrs = Math.max(0, Math.round(48 - hoursWet));
  let band = "Low", color = "#15803d", action = "Keep airflow steady and re-check moisture in 12 hours.";
  if (score >= 75) { band = "Critical"; color = "#b91c1c"; action = "Near or past critical threshold. Avoid spreading spores with uncontained fans and schedule a professional inspection."; }
  else if (score >= 50) { band = "High"; color = "#c2410c"; action = "Deploy LGR dehumidification now, pull saturated carpet pad/baseboards, and drive indoor RH below 50%."; }
  else if (score >= 28) { band = "Elevated"; color = "#b45309"; action = "Increase dehumidification and directed airflow to finish drying inside the 24-48 hour window."; }
  return { score, band, color, dewPointF: Number(dewPointF.toFixed(1)), remainingWindowHrs, action };
}

function update() {
  const r = calcMoldRisk({
    hoursWet: Number(document.getElementById("hours").value) || 0,
    tempF: Number(document.getElementById("temp").value) || 72,
    rh: Number(document.getElementById("rh").value) || 50,
    material: document.getElementById("material").value,
    airflow: document.getElementById("airflow").value
  });
  document.getElementById("score").textContent = r.score + "/100";
  document.getElementById("score").style.color = r.color;
  document.getElementById("band").textContent = r.band + " Risk";
  document.getElementById("band").style.color = r.color;
  document.getElementById("dew").textContent = r.dewPointF + " °F";
  document.getElementById("window").textContent = r.remainingWindowHrs + " hrs";
  document.getElementById("action").textContent = r.action;
}
["hours","temp","rh","material","airflow"].forEach(id => document.getElementById(id).addEventListener("input", update));
update();
