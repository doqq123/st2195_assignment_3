import sqlite3
import pandas as pd



conn = sqlite3.connect('airline2.db')

airports = pd.read_csv("airports.csv")
carriers = pd.read_csv("carriers.csv")
planes = pd.read_csv("plane-data.csv")

airports.to_sql('airports', con=conn, index=False, if_exists='replace')
carriers.to_sql('carriers', con=conn, index=False, if_exists='replace')
planes.to_sql('planes', con=conn, index=False, if_exists='replace')


for year in range(2000, 2006):
    ontime = pd.read_csv(str(year)+".csv", encoding = "ISO-8859-1")
    ontime.to_sql('ontime', con = conn, if_exists = 'append', index = False)


c = conn.cursor()
c.execute('''
SELECT model AS model, AVG(ontime.DepDelay) AS avg_delay
FROM planes JOIN ontime USING(tailnum)
WHERE ontime.Cancelled = 0 AND ontime.Diverted = 0 AND ontime.DepDelay > 0
GROUP BY model
ORDER BY avg_delay
''')

rows = c.fetchall()

for row in rows:
    print(row)

c.fetchall()
print("All files imported successfully!")

conn.close()