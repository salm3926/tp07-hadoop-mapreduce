#!/bin/bash
set -e

export HADOOP_HOME=/opt/hadoop
export HADOOP_CONF_DIR=/tmp/tp07-conf
export HADOOP_MAPRED_HOME=/opt/hadoop

mkdir -p "$HADOOP_CONF_DIR"
cp -r /opt/hadoop/etc/hadoop/. "$HADOOP_CONF_DIR/"

mkdir -p /tmp/hadoop-lab/namenode
mkdir -p /tmp/hadoop-lab/datanode

cat > "$HADOOP_CONF_DIR/core-site.xml" <<'EOF'
<configuration>
    <property>
        <name>fs.defaultFS</name>
        <value>hdfs://hadoop:9000</value>
    </property>
</configuration>
EOF

cat > "$HADOOP_CONF_DIR/hdfs-site.xml" <<'EOF'
<configuration>
    <property>
        <name>dfs.replication</name>
        <value>1</value>
    </property>
    <property>
        <name>dfs.namenode.name.dir</name>
        <value>file:///tmp/hadoop-lab/namenode</value>
    </property>
    <property>
        <name>dfs.datanode.data.dir</name>
        <value>file:///tmp/hadoop-lab/datanode</value>
    </property>
</configuration>
EOF

cat > "$HADOOP_CONF_DIR/mapred-site.xml" <<'EOF'
<configuration>
    <property>
        <name>mapreduce.framework.name</name>
        <value>yarn</value>
    </property>
    <property>
        <name>mapreduce.application.classpath</name>
        <value>/opt/hadoop/share/hadoop/mapreduce/*,/opt/hadoop/share/hadoop/mapreduce/lib/*</value>
    </property>
    <property>
        <name>mapreduce.map.memory.mb</name>
        <value>512</value>
    </property>
    <property>
        <name>mapreduce.reduce.memory.mb</name>
        <value>512</value>
    </property>
    <property>
        <name>mapreduce.map.java.opts</name>
        <value>-Xmx384m</value>
    </property>
    <property>
        <name>mapreduce.reduce.java.opts</name>
        <value>-Xmx384m</value>
    </property>
    <property>
        <name>yarn.app.mapreduce.am.resource.mb</name>
        <value>512</value>
    </property>
    <property>
        <name>yarn.app.mapreduce.am.command-opts</name>
        <value>-Xmx384m</value>
    </property>
</configuration>
EOF

cat > "$HADOOP_CONF_DIR/yarn-site.xml" <<'EOF'
<configuration>
    <property>
        <name>yarn.resourcemanager.hostname</name>
        <value>hadoop</value>
    </property>
    <property>
        <name>yarn.nodemanager.aux-services</name>
        <value>mapreduce_shuffle</value>
    </property>
    <property>
        <name>yarn.nodemanager.resource.memory-mb</name>
        <value>2048</value>
    </property>
    <property>
        <name>yarn.scheduler.minimum-allocation-mb</name>
        <value>512</value>
    </property>
    <property>
        <name>yarn.scheduler.maximum-allocation-mb</name>
        <value>2048</value>
    </property>
    <property>
        <name>yarn.nodemanager.vmem-check-enabled</name>
        <value>false</value>
    </property>
    <property>
        <name>yarn.nodemanager.env-whitelist</name>
        <value>JAVA_HOME,HADOOP_COMMON_HOME,HADOOP_HDFS_HOME,HADOOP_CONF_DIR,HADOOP_YARN_HOME,HADOOP_MAPRED_HOME,PATH,LANG,TZ</value>
    </property>
</configuration>
EOF

if [ ! -f /tmp/hadoop-lab/namenode/current/VERSION ]; then
    hdfs namenode -format -nonInteractive
fi

hdfs --daemon start namenode
hdfs --daemon start datanode

yarn --daemon start resourcemanager
yarn --daemon start nodemanager

echo "Hadoop services started."

tail -f /dev/null
