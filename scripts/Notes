# Cloud-Based Log Monitoring System on AWS

## 1. Project Overview

The Cloud-Based Log Monitoring System is a Linux-based monitoring project built using AWS EC2, Bash scripting, and Amazon Simple Notification Service (SNS).

The system monitors system log files on an Ubuntu EC2 instance and searches for important error messages such as `error`, `critical`, and `failed`.

When matching log entries are detected, the Bash script sends an alert through Amazon SNS. A cron job can be configured to execute the monitoring script automatically at regular intervals.

### Project Objectives

- Monitor system logs on an AWS EC2 instance.
- Automatically identify error and critical messages.
- Send email notifications using Amazon SNS.
- Automate monitoring using Linux cron jobs.
- Use IAM permissions to securely access AWS services.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Hosts the Ubuntu Linux server |
| Ubuntu Linux | Operating system |
| Bash Scripting | Automates log monitoring |
| Amazon SNS | Sends email notifications |
| AWS IAM | Controls permissions for SNS publishing |
| AWS CLI | Communicates with AWS services |
| Cron | Schedules automated script execution |

## 3. Project Architecture

The project follows this workflow:

1. An Ubuntu EC2 instance runs on AWS.
2. The Bash script reads the system log file `/var/log/syslog`.
3. It searches for messages containing `error`, `critical`, or `failed`.
4. If matching entries are found, the script prepares an alert.
5. AWS CLI publishes the alert to an SNS topic.
6. Amazon SNS sends the notification to its confirmed email subscribers.
7. Cron can execute the script periodically without manual intervention.

**Architecture flow:**

EC2 Ubuntu Instance → System Log (`/var/log/syslog`) → Bash Monitoring Script → AWS CLI → Amazon SNS → Email Notification

## 4. AWS Infrastructure Setup

### 4.1 Create an EC2 Instance

- Launch an EC2 instance in AWS.
- Select Ubuntu Server as the operating system.
- Configure the required network and security settings.
- Connect to the instance using SSH.

### 4.2 Create an SNS Topic

1. Open the Amazon SNS service in the AWS Console.
2. Create a topic named `log-monitoring`.
3. Select the appropriate topic type.
4. Create an email subscription using your email address.
5. Open the confirmation email and confirm the subscription.

**SNS Topic ARN:**

`arn:aws:sns:ap-southeast-2:503440159258:log-monitoring`

**AWS Region:** `ap-southeast-2`

### 4.3 Configure IAM Permissions

An IAM role should be attached to the EC2 instance to allow it to publish notifications to the SNS topic.

The required permission is:

- `sns:Publish`

The policy should restrict access to the specific SNS topic ARN.

Using an EC2 IAM role avoids storing AWS access keys directly inside the Bash script.

## 5. Install and Configure AWS CLI

Install the AWS CLI on the Ubuntu instance.

Update the package list:

```bash
sudo apt update
```

Install unzip:

```bash
sudo apt install unzip -y
```

Install AWS CLI v2:

```bash
curl -fsSL https://awscli.amazonaws.com/v2/install.sh | sudo bash -s -- --system
```

Verify the installation:

```bash
/usr/local/bin/aws --version
```

The script uses the AWS CLI to publish notifications to Amazon SNS.

## 6. Create the Log Monitoring Script

Create a Bash script:

```bash
nano /home/ubuntu/log_monitor.sh
```

Add the following script:

```bash
#!/bin/bash

SNS_TOPIC_ARN="arn:aws:sns:ap-southeast-2:503440159258:log-monitoring"
AWS_REGION="ap-southeast-2"

LOG_FILE="/var/log/syslog"

ERRORS=$(grep -Ei "error|critical|failed" "$LOG_FILE" | tail -n 10)

if [ -n "$ERRORS" ]; then

    echo "Errors Detected!"

    MESSAGE="ALERT: Errors detected on EC2 server.

Server: $(hostname)

Detected Logs:
$ERRORS"

    if /usr/local/bin/aws sns publish \
        --topic-arn "$SNS_TOPIC_ARN" \
        --region "$AWS_REGION" \
        --subject "EC2 log monitoring alerts" \
        --message "$MESSAGE"; then

        echo "Alert sent successfully"

    else
        echo "Failed to send SNS notification."
    fi

else
    echo "No errors detected."
fi
```

Save the file.

Make the script executable:

```bash
chmod +x /home/ubuntu/log_monitor.sh
```

### Script Explanation

| Command | Purpose |
|---|---|
| `#!/bin/bash` | Specifies Bash as the script interpreter |
| `SNS_TOPIC_ARN` | Stores the SNS topic ARN |
| `AWS_REGION` | Specifies the AWS region |
| `LOG_FILE` | Defines the system log file |
| `grep -Ei` | Searches for matching error keywords, ignoring case |
| `tail -n 10` | Gets the latest 10 matching log entries |
| `if [ -n "$ERRORS" ]` | Checks whether matching entries exist |
| `hostname` | Retrieves the EC2 instance hostname |
| `aws sns publish` | Publishes the alert to the SNS topic |

The script sends a notification only when matching log entries are found.

## 7. Test the Monitoring Script

Run the script manually:

```bash
/home/ubuntu/log_monitor.sh
```

If matching error entries are found, the output should indicate that errors were detected.

The AWS CLI should return a successful SNS publish response containing a `MessageId`.

Example:

```text
Errors Detected!
{
    "MessageId": "SNS_MESSAGE_ID"
}
Alert sent successfully
```

Check the email inbox and spam folder for the notification. The SNS email subscription must be confirmed.

## 8. Automate Monitoring Using Cron

Cron is a Linux scheduling service that executes commands automatically at specified times.

Open the current user's crontab:

```bash
crontab -e
```

Add the following entry:

```bash
*/5 * * * * /home/ubuntu/log_monitor.sh >> /home/ubuntu/log_monitor_cron.log 2>&1
```

This schedules the script to run every five minutes.

### Cron Expression Explanation

| Field | Value | Meaning |
|---|---|---|
| Minute | `*/5` | Every five minutes |
| Hour | `*` | Every hour |
| Day of month | `*` | Every day |
| Month | `*` | Every month |
| Day of week | `*` | Every day of the week |

### Output Redirection

- `>>` appends output to the cron log file.
- `2>&1` redirects error messages to the same file.
- `log_monitor_cron.log` stores the script's execution output.

Verify the cron entry:

```bash
crontab -l
```

Check the cron service:

```bash
sudo systemctl status cron
```

Check the execution log after the scheduled job has run:

```bash
cat /home/ubuntu/log_monitor_cron.log
```

## 9. Security Considerations

- Use an IAM role attached to the EC2 instance.
- Follow the principle of least privilege by allowing only the required SNS publishing action on the designated topic.
- Avoid storing AWS access keys directly in scripts.
- Use appropriate EC2 security group rules.
- Keep the Ubuntu operating system and AWS CLI updated.

## 10. Testing and Validation

The following checks can be used to validate the project:

| Test | Expected Result |
|---|---|
| Run the script manually | Script searches the system log |
| Matching errors exist | Error entries are detected |
| SNS publishing succeeds | AWS CLI returns a MessageId |
| Email subscription is confirmed | SNS can deliver email notifications |
| Cron entry is installed | Script runs on the configured schedule |
| Cron output is generated | Execution output is written to the cron log |

## 11. Current Project Scope and Limitations

- The monitoring script checks `/var/log/syslog` for selected keywords.
- It retrieves the latest 10 matching entries.
- Cron-based monitoring is periodic, not instantaneous.
- The current script may send repeated alerts if the same matching log entries remain in the log file.
- Log rotation and duplicate-alert prevention are additional improvements to implement.

## 12. Future Enhancements

- Implement log rotation using Linux `logrotate`.
- Prevent duplicate notifications by tracking previously processed log entries.
- Monitor additional system log files.
- Add CPU, memory, and disk usage monitoring.
- Create CloudWatch dashboards and alarms.
- Improve alert formatting and severity classification.

## 13. Skills Demonstrated

- AWS EC2 administration
- Linux system administration
- Bash scripting and automation
- AWS CLI usage
- Amazon SNS notifications
- IAM role and policy configuration
- Cron job scheduling
- Linux log analysis and troubleshooting

## Conclusion

This project demonstrates how Linux Bash scripting and AWS services can be combined to build a basic automated log monitoring and alerting system.

It provides practical experience in cloud infrastructure, Linux administration, automation, IAM security, and AWS notification services.
