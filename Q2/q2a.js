// q2a.js
// Q2a: Daily avg per city by month, Monthly avg per city, Hottest/Coldest cities (Jan-Jun 2025)
// DB: weatherdb
// Collection: temperatures

// Helper: parse date string
const addDateObjStage = { $addFields: { dateObj: { $dateFromString: { dateString: "$date" } } } };

// 1) Daily average temperature per city by month 
// Output: { city, month (YYYY-MM), day (YYYY-MM-DD), daily_avg_temp }
print("=== Q2a.1: Daily average temperature per city by month ===");
db.temperatures.aggregate([
  addDateObjStage,
  // create month and day strings
  { $addFields: {
      day: { $dateToString: { format: "%Y-%m-%d", date: "$dateObj" } },
      month: { $dateToString: { format: "%Y-%m", date: "$dateObj" } }
  }},
  // group by city + day (there should be one doc per city/day, but do this defensively)
  { $group: {
      _id: { city: "$city", month: "$month", day: "$day" },
      daily_avg_temp: { $avg: "$temp.avg_c" }
  }},
  { $project: {
      _id: 0,
      city: "$_id.city",
      month: "$_id.month",
      day: "$_id.day",
      daily_avg_temp: { $round: ["$daily_avg_temp", 2] }
  }},
  { $sort: { city: 1, month: 1, day: 1 } }
]).forEach(printjson);

// 2) Monthly average temperature per city 
// Output: { city, month (YYYY-MM), monthly_avg_temp }
print("=== Q2a.2: Monthly average temperature per city ===");
db.temperatures.aggregate([
  addDateObjStage,
  { $addFields: { month: { $dateToString: { format: "%Y-%m", date: "$dateObj" } } } },
  { $group: {
      _id: { city: "$city", month: "$month" },
      monthly_avg_temp: { $avg: "$temp.avg_c" },
      days_counted: { $sum: 1 }
  }},
  { $project: {
      _id: 0,
      city: "$_id.city",
      month: "$_id.month",
      monthly_avg_temp: { $round: ["$monthly_avg_temp", 2] },
      days_counted: 1
  }},
  { $sort: { city: 1, month: 1 } }
]).forEach(printjson);

// 3) Identify hottest and coldest cities overall (Jan 1 - Jun 30, 2025)
// We'll compute avg across the entire period, then return top-1 hottest and top-1 coldest,
// and also show top-5 lists for context.
print("=== Q2a.3: Hottest/Coldest cities (Jan 1 - Jun 30, 2025) ===");
const periodMatch = {
  $match: {
    dateObj: { $gte: ISODate("2025-01-01T00:00:00Z"), $lte: ISODate("2025-06-30T23:59:59Z") }
  }
};

db.temperatures.aggregate([
  addDateObjStage,
  periodMatch,
  { $group: { _id: "$city", avg_temp_over_period: { $avg: "$temp.avg_c" }, records: { $sum: 1 } } },
  { $project: { _id: 0, city: "$_id", avg_temp_over_period: { $round: ["$avg_temp_over_period", 2] }, records: 1 } },
  { $sort: { avg_temp_over_period: -1 } }
]).toArray().slice(0, 0) /* no-op to avoid big output here */;
//
// Because printing all cities can be long, we separately print the top 5 and bottom 5 and
// highlight the single hottest and single coldest:
const cityAvgs = db.temperatures.aggregate([
  addDateObjStage,
  periodMatch,
  { $group: { _id: "$city", avg_temp_over_period: { $avg: "$temp.avg_c" }, records: { $sum: 1 } } },
  { $project: { _id: 0, city: "$_id", avg_temp_over_period: { $round: ["$avg_temp_over_period", 2] }, records: 1 } },
  { $sort: { avg_temp_over_period: -1 } }
]).toArray();

if (cityAvgs.length === 0) {
  print("No data found for Jan-Jun 2025.");
} else {
  print("--- Top 5 hottest cities (by avg over period) ---");
  cityAvgs.slice(0,5).forEach(printjson);
  print("--- Top 5 coldest cities (by avg over period) ---");
  cityAvgs.slice(-5).reverse().forEach(printjson); // bottom 5
  print("--- Single hottest city ---");
  printjson(cityAvgs[0]);
  print("--- Single coldest city ---");
  printjson(cityAvgs[cityAvgs.length - 1]);
}