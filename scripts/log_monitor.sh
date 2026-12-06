#!/bin/bash

#SNS topic ARN 

SNS_TOPIC_ARN="arn:aws:sns:ap-southeast-2:207107428715:log-monitoring-alerts"

#linux_log file

LOG_FILE="/var/log/syslog"

if [ ! -r "$LOG_FILE" ]; then
    echo "ERROR: Cannot read log file"
    exit 1
fi

#search for errors

ERRORS=$(grep -Ei "error|critical|failed" "$LOG_FILE" | tail -n 10)

#check whether error exist

if [ -n "$ERRORS" ]; then 
	echo "Errors detected!"

 MESSAGE="ALERT: Errors detected on EC2 server 

 server: $(hostname)

 Detected Logs: $ERRORS "
 
 #send SNS notification 

if /usr/local/bin/aws sns publish \
    --topic-arn "$SNS_TOPIC_ARN" \
    --subject "EC2 Log Monitoring Alert" \
    --message "$MESSAGE" \
    --region ap-southeast-2
then
    echo "SNS notification sent successfully."
else
    echo "ERROR: SNS notification failed."
    exit 1
fi
else
    echo "No Critical Error Detected."
fi
