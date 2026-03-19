library(DBI)
library(RSQLite)
library(readr)
library(dplyr)


conn <- dbConnect(RSQLite::SQLite(), "airline2.db")

airports <- read_csv("airports.csv")
carriers <- read_csv("carriers.csv")
planes   <- read_csv("plane-data.csv")

dbWriteTable(conn, "airports", airports, overwrite = TRUE)
dbWriteTable(conn, "carriers", carriers, overwrite = TRUE)
dbWriteTable(conn, "planes",   planes,   overwrite = TRUE)

for (year in 2000:2005) {
  ontime <- read_csv(paste0(year, ".csv"), locale = locale(encoding = "ISO-8859-1"))
  dbWriteTable(conn, "ontime", ontime, append = TRUE)
}

query <- "
SELECT model AS model, AVG(ontime.DepDelay) AS avg_delay
FROM planes JOIN ontime USING(tailnum)
WHERE ontime.Cancelled = 0 AND ontime.Diverted = 0 AND ontime.DepDelay > 0
GROUP BY model
ORDER BY avg_delay"

result <- dbGetQuery(conn, query)
print(result)

cat('All files imported successfully!\n')
