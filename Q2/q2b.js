// q2b.js
// Q2b: Top 5 hottest/coldest days nationwide, rain-check for a city/date, 7-day moving avg for a city
// DB: weatherdb
// Collections: temperatures, weather

// 1) Top 5 hottest days nationwide (by national daily average)
print("=== Q2b.1: Top 5 hottest days nationwide (national daily average) ===");
db.temperatures.aggregate([
  { $addFields: { dateObj: { $dateFromString: { dateString: "$date" } } } },
  { $group: {
      _id: { day: { $dateToString: { format: "%Y-%m-%d", date: "$dateObj" } } },
      national_avg_temp: { $avg: "$temp.avg_c" },
      records: { $sum: 1 }
  }},
  { $project: { _id: 0, day: "$_id.day", national_avg_temp: { $round: ["$national_avg_temp", 2] }, records: 1 } },
  { $sort: { national_avg_temp: -1 } },
  { $limit: 5 }
]).forEach(printjson);

// 2) Top 5 coldest days nationwide
print("=== Q2b.2: Top 5 coldest days nationwide (national daily average) ===");
db.temperatures.aggregate([
  { $addFields: { dateObj: { $dateFromString: { dateString: "$date" } } } },
  { $group: {
      _id: { day: { $dateToString: { format: "%Y-%m-%d", date: "$dateObj" } } },
      national_avg_temp: { $avg: "$temp.avg_c" },
      records: { $sum: 1 }
  }},
  { $project: { _id: 0, day: "$_id.day", national_avg_temp: { $round: ["$national_avg_temp", 2] }, records: 1 } },
  { $sort: { national_avg_temp: 1 } },
  { $limit: 5 }
]).forEach(printjson);

// 3) Rain-check for a given city & date 
// Change these two values for the city/date you want to check
const CHECK_CITY = "Kolkata";
const CHECK_DATE = "2025-03-15"; // YYYY-MM-DD

print(`=== Q2b.3: Rain-check for ${CHECK_CITY} on ${CHECK_DATE} ===`);

// Build dateObj range for that day (midnight to next midnight)
const start = ISODate(CHECK_DATE + "T00:00:00Z");
const end   = ISODate(CHECK_DATE + "T23:59:59Z");

// Look up weather docs for that city/day
const weatherDocs = db.weather.aggregate([
  { $addFields: { dateObj: { $dateFromString: { dateString: "$date" } } } },
  { $match: { city: CHECK_CITY, dateObj: { $gte: start, $lte: end } } },
  { $project: { _id: 0, city: 1, date: 1, precip_mm: 1, condition: 1 } }
]).toArray();

if (weatherDocs.length === 0) {
  print("No weather document found for that city/day.");
} else {
  // Determine if raining according to precip or condition string
  const maxPrecip = Math.max.apply(null, weatherDocs.map(d => (d.precip_mm || 0)));
  const conds = weatherDocs.map(d => (d.condition || "").toString()).filter(Boolean);
  const rainingByCond = conds.some(c => /rain|drizzle|shower|thunder/i.test(c));
  const raining = (maxPrecip > 0) || rainingByCond;
  printjson({ city: CHECK_CITY, date: CHECK_DATE, raining: raining, max_precip_mm: maxPrecip, conditions: conds });
}

// ---------- 4) 7-day moving average for a given city ----------
// Change this to the city you want
const MOVING_CITY = "Kolkata";
print(`=== Q2b.4: 7-day moving average daily temp for ${MOVING_CITY} ===`);

db.temperatures.aggregate([
  { $addFields: { dateObj: { $dateFromString: { dateString: "$date" } } } },
  { $match: { city: MOVING_CITY } },
  { $group: {
      _id: { day: { $dateToString: { format: "%Y-%m-%d", date: "$dateObj" } } },
      day_date: { $min: "$dateObj" },
      avg_temp: { $avg: "$temp.avg_c" }
  }},
  { $sort: { day_date: 1 } },
  // Use documents window of last 7 records (current + previous 6)
  { $setWindowFields: {
      sortBy: { day_date: 1 },
      output: {
        moving_avg_7day: { $avg: "$avg_temp", window: { documents: [-6, 0] } }
      }
  }},
  { $project: { _id: 0, day: "$_id.day", avg_temp: { $round: ["$avg_temp", 2] }, moving_avg_7day: { $round: ["$moving_avg_7day", 2] } } }
]).forEach(printjson);