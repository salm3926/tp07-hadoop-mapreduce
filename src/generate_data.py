import csv
import random
from datetime import datetime, timedelta

random.seed(42)

departments = [
    "Computer Science",
    "Mathematics",
    "Physics"
]

event_types = [
    "check-in",
    "open-course",
    "library-entry"
]

start_time = datetime(2026, 11, 10, 7, 0, 0)

with open("data/campus_events_large.csv", "w",
          newline="", encoding="utf-8") as file:

    writer = csv.writer(file)

    writer.writerow([
        "event_id",
        "student_id",
        "event_type",
        "department",
        "event_time"
    ])

    for i in range(1, 10001):

        student_id = f"S{random.randint(100, 999)}"
        event_type = random.choice(event_types)
        department = random.choice(departments)

        event_time = start_time + timedelta(
            minutes=random.randint(0, 600)
        )

        writer.writerow([
            i,
            student_id,
            event_type,
            department,
            event_time.strftime("%Y-%m-%dT%H:%M:%SZ")
        ])

print("Dataset generated successfully.")
print("Total records: 10000")