#!/bin/bash

set -e

cd /workspace

JAR=/opt/hadoop/share/hadoop/tools/lib/hadoop-streaming-3.4.1.jar
PY=/opt/miniconda/bin/python3
BASE=/user/hadoop/tp07
DEMO="$BASE/demo-$(date +%s)"

echo "========================================"
echo " TP07 - Hadoop MapReduce"
echo "========================================"

hdfs dfs -mkdir -p "$DEMO"

# Task 2 - WordCount

echo "TASK 2 - WORDCOUNT"

hadoop jar "$JAR" \
  -D mapreduce.job.name=WordCount \
  -D mapreduce.job.reduces=1 \
  -files src/wc_mapper.py,src/wc_reducer.py \
  -mapper "$PY wc_mapper.py" \
  -reducer "$PY wc_reducer.py" \
  -input "$BASE/input/wordcount.txt" \
  -output "$DEMO/wordcount"

# Task 3.A - Department counts

echo "TASK 3.A - DEPARTMENT COUNTS"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Department_Counts \
  -D mapreduce.job.reduces=1 \
  -files src/campus_mapper.py,src/campus_reducer.py \
  -mapper "$PY campus_mapper.py" \
  -reducer "$PY campus_reducer.py" \
  -input "$BASE/input/campus_events.csv" \
  -output "$DEMO/department-counts"

# Task 3.B - Event types

echo "TASK 3.B - EVENT TYPES"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Event_Types \
  -D mapreduce.job.reduces=1 \
  -files src/event_type_mapper.py,src/campus_reducer.py \
  -mapper "$PY event_type_mapper.py" \
  -reducer "$PY campus_reducer.py" \
  -input "$BASE/input/campus_events.csv" \
  -output "$DEMO/event-types"

# Task 3.C - Late check-ins

echo "TASK 3.C - LATE CHECKINS"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Late_Checkins \
  -D mapreduce.job.reduces=1 \
  -files src/late_mapper.py,src/identity_reducer.py \
  -mapper "$PY late_mapper.py" \
  -reducer "$PY identity_reducer.py" \
  -input "$BASE/input/campus_events.csv" \
  -output "$DEMO/late-checkins"

# Experiment A - Two reducers

echo "EXPERIMENT A - TWO REDUCERS"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Two_Reducers \
  -D mapreduce.job.reduces=2 \
  -files src/campus_mapper.py,src/campus_reducer.py \
  -mapper "$PY campus_mapper.py" \
  -reducer "$PY campus_reducer.py" \
  -input "$BASE/input/campus_events.csv" \
  -output "$DEMO/two-reducers"

# Experiment B - Combiner

echo "EXPERIMENT B - COMBINER"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Combiner \
  -D mapreduce.job.reduces=1 \
  -files src/campus_mapper.py,src/campus_reducer.py \
  -mapper "$PY campus_mapper.py" \
  -combiner "$PY campus_reducer.py" \
  -reducer "$PY campus_reducer.py" \
  -input "$BASE/input/campus_events.csv" \
  -output "$DEMO/combiner"

# Experiment C - Map-only

echo "EXPERIMENT C - MAP ONLY"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Map_Only \
  -D mapreduce.job.reduces=0 \
  -files src/late_mapper.py \
  -mapper "$PY late_mapper.py" \
  -input "$BASE/input/campus_events.csv" \
  -output "$DEMO/map-only"

# Experiment D - Large dataset

echo "EXPERIMENT D - LARGE DATASET"

hadoop jar "$JAR" \
  -D mapreduce.job.name=Large_Dataset_10000 \
  -D mapreduce.job.reduces=1 \
  -files src/campus_mapper.py,src/campus_reducer.py \
  -mapper "$PY campus_mapper.py" \
  -reducer "$PY campus_reducer.py" \
  -input "$BASE/large-input/campus_events_large.csv" \
  -output "$DEMO/large-dataset"

echo "========================================"
echo " ALL JOBS COMPLETED SUCCESSFULLY"
echo "========================================"

for job in wordcount department-counts event-types late-checkins two-reducers combiner map-only large-dataset
do
    echo ""
    echo "===== $job ====="
    hdfs dfs -cat "$DEMO/$job/part-*"
done

echo ""
echo "Results saved in: $DEMO"