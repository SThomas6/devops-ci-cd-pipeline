# Anything else
If there is anything else that I would need to copy and paste during Project setup please include it here

# Project - JUnit
To evidence that JUnit has run on your Project server I would like you to output the name of your unit tests(s) and whether they have passed or failed to the terminal window and note in your readme file when in the video I can find that evidence e.g. 1m30s

# Project - Checkstyle
To evidence that Checkstyle has run on your Project server I would like you to output the name of the Checkstyle rules that your code violates to the terminal window and note in your readme file when in the video I can find that evidence e.g. 1m30s




================================================================================
PROJECT SERVER README - CM6212 DevOps Individual CI/CD Pipeline
Student: Steffan (C24053582) | Team 13 - LifestyleApp
================================================================================

# Video Timestamps & Signposted Sections
================================================================================

Section 1 - Terraform Apply & Deployment       : 0m00s - XXmXXs
  - SUCCESS CHECKPOINT: terraform apply completes with "Apply complete"
  - RATIONALE: Terraform automates cloud VM provisioning on Azure DevTest Labs,
    ensuring repeatable, consistent infrastructure deployment

Section 2 - SSH into Project Server             : XXmXXs
  - SUCCESS CHECKPOINT: Successful SSH connection to the Project VM

Section 3 - Provisioning Progress               : XXmXXs - XXmXXs
  - SUCCESS CHECKPOINT: Shell script output shows each stage completing
  - RATIONALE: A single idempotent shell script automates the entire stack
    (OS packages, JDK, MariaDB, Git clone, Gradle build, app deployment)
    to eliminate manual configuration drift

Section 4 - JDK Verification                    : XXmXXs
  - SUCCESS CHECKPOINT: /opt/java/jdk-21.0.7 directory exists
  - SUCCESS CHECKPOINT: java -version reports 21.0.7
  - RATIONALE: JDK 21 installed to /opt/java per lab sheet requirements,
    with JAVA_HOME and PATH set in /etc/profile.d/ for persistence

Section 5 - Application Running on Port 8081    : XXmXXs
  - SUCCESS CHECKPOINT: Browser navigates to https://<IP>:8081 and loads
  - RATIONALE: Port 8081 avoids clash with Jenkins on port 8080. The app
    runs as a systemd service so it auto-restarts on reboot

Section 6 - JUnit Evidence                      : XXmXXs
  - SUCCESS CHECKPOINT: /var/log/server.log shows unit test names with
    PASS/FAIL status
  - RATIONALE: JUnit tests run automatically during the Gradle build to
    verify application correctness before deployment. H2 is used for
    testing only; MariaDB is the persistent on-disk production database

Section 7 - CheckStyle Evidence                 : XXmXXs
  - SUCCESS CHECKPOINT: /var/log/server.log shows CheckStyle rule
    violation names
  - RATIONALE: CheckStyle static analysis enforces coding standards as
    part of the build pipeline, catching style issues before deployment

Section 8 - Exercise Database                   : XXmXXs
  - SUCCESS CHECKPOINT: Examiner can interact with the application
    (e.g. create/retrieve a record) with no errors
  - RATIONALE: MariaDB provides persistent on-disk storage that survives
    VM reboots, with test data pre-loaded by the shell script


# How to Tell When Deployment Is Complete
================================================================================

The provisioning script outputs progress messages to the terminal. When you see:

    ============================================
    DEPLOYMENT COMPLETE
    LifestyleApp is running on port 8081
    ============================================

the system is ready. You can verify by:
1. Opening a browser and navigating to https://<PROJECT_SERVER_IP>:8081
2. The LifestyleApp login/home page should load
3. Search for or retrieve existing test data to confirm the database layer
   is operational (e.g. [DESCRIBE YOUR SPECIFIC TEST DATA ACTION HERE])


# Project - JUnit
================================================================================

Evidence that JUnit has run on the Project server can be found at
timestamp XXmXXs in the video.

The JUnit test output (test names and PASS/FAIL status) is logged to
/var/log/server.log during the Gradle build process.

To view this evidence on the server:
    sudo cat /var/log/server.log | grep -i "test"

Unit tests that run:
  - [LIST YOUR ACTUAL TEST CLASS/METHOD NAMES HERE, e.g.:]
  - UserControllerTest            - PASSED
  - LifestyleServiceTest          - PASSED
  - DatabaseConnectionTest        - PASSED


# Project - CheckStyle
================================================================================

Evidence that CheckStyle has run on the Project server can be found at
timestamp XXmXXs in the video.

The CheckStyle violation names are logged to /var/log/server.log during
the Gradle build process.

To view this evidence on the server:
    sudo cat /var/log/server.log | grep -i "checkstyle"

CheckStyle violations found:
  - [LIST YOUR ACTUAL CHECKSTYLE VIOLATIONS HERE, e.g.:]
  - JavadocMethod
  - MagicNumber
  - LineLength
  - WhitespaceAround


# Anything Else - Copy & Paste Reference
================================================================================

NOTE TO EXAMINER: The following items are provided for easy copy-paste
to eliminate potential typing errors.

## Git Repository URL
git.cardiff.ac.uk:C24053582/cm6212/lifestyleapp.git

## Application URL
https://<PROJECT_SERVER_IP>:8081

## JDK Location
/opt/java/jdk-21.0.7

## JAVA_HOME
/opt/java/jdk-21.0.7

## Application Log File (JUnit + CheckStyle Evidence)
/var/log/server.log

## View JUnit Evidence
sudo cat /var/log/server.log | grep -i "test"

## View CheckStyle Evidence
sudo cat /var/log/server.log | grep -i "checkstyle"

## Firewall Ports Open
8081 (LifestyleApp)

## Database
MariaDB - persistent on-disk database
Database name: lifestyleapp
Database user: root
Database password: comsc

================================================================================
END OF PROJECT README
================================================================================