# Please remember to cat out the initialAdminPassword

# Jenkins Plugins
Please list any plugins that you need to install

# Gitlab Repository
Please copy and paste the URL to your gitlab repository

# Gitlab Key
Please copy and paste the SSH KEY needed to access your gitlab repository

# Pre-Build Shell Script
Please copy and paste here any shell script snippets you need to initialize your database e.g. mysql -u root < schema.sql / mysql -u root < data.sql

# Build Shell Script
Please copy and paste here any shell script snippets you need to build your project e.g. gradle clean / gradle build etc

# Post-Build Task Shell Script
Please copy and paste here any shell script snippets you need to run your jar file e.g. nohup java -jar -Dprofile myjar.jar &

# JUnit Report Location
Please copy and paste here the path where I can find the JUnit test results, remember to visualize the results in Jenkins using an appropriate plugin

# Checkstyle Report Location
Please copy and paste here the path where I can find the Checkstyle test results, remember to visualize the results in Jenkins using an appropriate plugin

# Anything else
If there is anything else that I would need to copy and paste during Jenkins setup please include it here

# JUnit Timestamp
To evidence that JUnit has run on your Jenkins server I would like you to use an appropriate plugin (your choice) to visualize the output of having run your unit tests(s) and whether they have passed or failed and note in your readme file when in the video I can find that evidence e.g. 1m30s

# Checkstyle Timestamp
To evidence that Checkstyle has run on your Jenkins server I would like you to use an appropriate plugin (your choice) to visualize the output of having run checkstyle and which rules your code violates and note in your readme file when in the video I can find that evidence e.g. 1m30s



================================================================================
  JENKINS SERVER README — CM6212 Individual CI/CD Pipeline Assessment
  Student: Steffan (C24053582) | Team 13 — LifestyleApp
================================================================================

TABLE OF CONTENTS
-----------------
  1. Overview
  2. Pre-Installed Software Summary
  3. Accessing Jenkins
  4. Repository URL (Copy-Paste Ready)
  5. SSH Deployment Key (Copy-Paste Ready)
  6. Jenkins Pipeline Configuration — Step-by-Step
  7. Build Step Shell Script Snippet (Copy-Paste Ready)
  8. Post-Build Actions Configuration
  9. Verifying a Successful Build
  10. Exercising the Database
  11. Tool Paths Reference
  12. Video Evidence Timestamps
  13. Rationale for Key Deployment Choices
  14. Troubleshooting


================================================================================
1. OVERVIEW
================================================================================

This Jenkins server is provisioned via Terraform on Azure DevTest Labs,
running AlmaLinux 9. The shell script (jenkins-vm-script.sh) automatically
installs:

  - MariaDB (with lifestyleapp database and test data)
  - JRE 21 via system package manager (to run Jenkins)
  - 3 versions of JDK into /opt/java/
  - 3 versions of Gradle into /opt/gradle/
  - Git (for repository access)
  - Jenkins (as a system service on port 8080, enabled to survive reboots)

Jenkins is NOT configured automatically — the pipeline must be set up
manually following the steps below. The pipeline compiles, tests (JUnit),
inspects (CheckStyle), and deploys the LifestyleApp Spring Boot application
to port 8081 on the same server.


================================================================================
2. PRE-INSTALLED SOFTWARE SUMMARY
================================================================================

  Service/Tool          Version             Location / Notes
  ---------------       ---------           ----------------------------------
  MariaDB               System default      Database: lifestyleapp
                                            User: root / Password: comsc
  JRE 21                System package      /usr/bin/java (runs Jenkins)
  JDK 17.0.17+10        Temurin (Adoptium)  /opt/java/jdk-17.0.17+10
  JDK 21.0.7+6          Temurin (Adoptium)  /opt/java/jdk-21.0.7+6
  JDK 25.0.1            Oracle              /opt/java/jdk-25.0.1
  Gradle 8.13           gradle.org          /opt/gradle/gradle-8.13
  Gradle 8.14.3         gradle.org          /opt/gradle/gradle-8.14.3
  Gradle 9.2.1          gradle.org          /opt/gradle/gradle-9.2.1
  Jenkins               LTS (system svc)    Port 8080 (enabled + started)
  Git                   System package      Required for Jenkins Git plugin
  Firewall              firewalld           Ports 8080 and 8081 open only


================================================================================
3. ACCESSING JENKINS
================================================================================

  1. Open a browser and navigate to:

       http://<JENKINS-SERVER-IP>:8080

  2. You will see the "Unlock Jenkins" screen.

  3. SSH into the server to retrieve the initial admin password:

       ssh -i cloud.key adminuser@<JENKINS-SERVER-IP>
       sudo cat /var/lib/jenkins/secrets/initialAdminPassword

================================================================================
4. GITLAB DEPLOY KEY 
================================================================================

Run this command on the Jenkins VM to get the public key:
  sudo cat /var/lib/jenkins/.ssh/deploy_key.pub

Then go to: git.cardiff.ac.uk > c24053582/team_13_lifestyle_app >
            Settings > Repository > Deploy Keys

Click "Add new key"
Title: jenkins-deploy
Key: <paste the output from the command above>
Tick "Grant write permissions to this key"
Click "Add key"



================================================================================
4. JENKINS PIPELINE CONFIGURATION — STEP-BY-STEP
================================================================================

STEP 1: Initial Setup
---------------------
  1. Paste the initial admin password (from Section 3) and click "Continue"
  2. Click "Install Suggested Plugins" — wait for installation to complete
  3. Create an admin user:
       Username: admin
       Password: admin
       Full name: Admin
       Email: admin@admin.com
  4. Accept the default Jenkins URL and click "Save and Finish"
  5. Click "Start using Jenkins"

  SUCCESS CHECKPOINT: You should see the Jenkins dashboard with
  "Welcome to Jenkins!" message.

STEP 2: Install Additional Plugins
------------------------------------
  1. Go to: Settings > Plugins > Available plugins
  2. Search for and install:
       - "Warnings"   (for CheckStyle visualisation)
       - "GitLab"
  3. Click "Install" and wait for completion
  4. Return to the Jenkins dashboard

  SUCCESS CHECKPOINT: Plugins appear under
  Manage Jenkins > Plugins > Installed plugins.

STEP 3: Create Freestyle Job
-----------------------------
  1. Click "Create a job"
  2. Enter the job name:

       lifestyleapp

  3. Select "Freestyle project"
  4. Click "OK"

STEP 4: Configure Source Code Management (Git)
-----------------------------------------------
  1. Scroll to "Source Code Management" and select "Git"
  2. Paste the Repository URL from Section 4:

       git@git.cardiff.ac.uk:c24053582/team_13_lifestyle_app.git

  3. A red error will appear — this is expected (no credentials yet)
  4. Click "Add" > "Gloabl" 
  5. Select "SSH Username with Private Key"
  6. Click "Next"
  7. Set Username to:

       git

  8. Under Private Key, click "Enter Directly" > "Add"
  9. Paste the full deployment private key. To get it, run this
     command on the Jenkins VM:

       sudo cat /var/lib/jenkins/.ssh/deploy_key

     Copy the ENTIRE output including the BEGIN and END markers.

  10. Click "Create"
  11. Back in the Credentials dropdown, select the "git" credential
      — the red error should disappear
  12. Change Branch Specifier from */master to:

       */development

  SUCCESS CHECKPOINT: No red error text under the repository URL.

STEP 5: Configure Build Trigger (GitLab Webhook)
-------------------------------------------------
  1. Scroll to "Triggers"
  2. Tick "Trigger builds remotely (e.g., from scripts)"
  3. Set the Authentication Token to:

       lifestyle-build-token

  4. Go to GitLab:
     git.cardiff.ac.uk > c24053582/team_13_lifestyle_app >
     Settings > Webhooks

  5. Click "Add new webhook"

  6. Set the URL to:

       http://<JENKINS_VM_IP>:8080/job/LifestyleApp/build?token=lifestyle-build-token

     Replace <JENKINS_VM_IP> with the actual IP of your Jenkins VM.

  7. Select "Push events" as the trigger
  8. Untick "Enable SSL verification" (Jenkins is HTTP not HTTPS)
  9. Click "Add webhook"
  10. Click "Test" > "Push events" to verify it triggers a build

  SUCCESS CHECKPOINT: Jenkins starts a new build when you click Test.

STEP 6: Add Build Step (Execute Shell)
----------------------------------------
  1. Scroll to "Build Steps"
  2. Click "Add build step" > "Execute Shell"
  3. Paste the ENTIRE shell script from Section 7 below into the
     Command field

STEP 7: Add Post-Build Actions
--------------------------------
  Follow the instructions in Section 8 below.

STEP 8: Save and Build
------------------------
  1. Click "Save"
  2. Click "Build Now" in the left sidebar
  3. Click on the build number (e.g. #1) > "Console Output" to watch
     the build progress in real time

  SUCCESS CHECKPOINT: Build finishes with a GREEN TICK and
  "Finished: SUCCESS" in the console output.


================================================================================
7. BUILD STEP SHELL SCRIPT SNIPPET (COPY-PASTE READY)
================================================================================

Paste the following into Build Steps > Execute Shell > Command:

---BEGIN SNIPPET---

#!/bin/bash

# ============================================================
# CI/CD Build Script for LifestyleApp (Jenkins Execute Shell)
# Compiles, tests (JUnit), inspects (CheckStyle), and deploys
# ============================================================

# Set JAVA_HOME to JDK 17 for building (matches build.gradle toolchain)
export JAVA_HOME=/opt/java/jdk-17.0.17+10
export PATH=$JAVA_HOME/bin:$PATH

# Use Gradle 8.13 (compatible with the project)
export PATH=/opt/gradle/gradle-8.13/bin:$PATH

echo "===== Environment ====="
echo "JAVA_HOME: $JAVA_HOME"
java -version
gradle --version

# Make Gradle wrapper executable
chmod +x gradlew

# Clean, compile, and run JUnit tests
echo "===== Building and Running JUnit Tests ====="
./gradlew clean build --info

# Run CheckStyle code inspection
echo "===== Running CheckStyle Inspection ====="
./gradlew checkstyleMain checkstyleTest || true

# Stop any previously running instance of the application
echo "===== Stopping Existing Application ====="
pkill -f 'java.*LifestyleApp' || true
sleep 5

# Switch to JDK 21 for running the application (runtime JDK)
echo "===== Deploying Application ====="
export JAVA_HOME=/opt/java/jdk-21.0.7+6
export PATH=$JAVA_HOME/bin:$PATH

# Start the application on port 8081 in the background
nohup java -jar build/libs/LifestyleApp-0.0.1-SNAPSHOT.jar \
  --server.port=8081 > /var/log/server.log 2>&1 &

# Wait for Spring Boot to fully initialise
echo "===== Waiting for Application to Start (30s) ====="
sleep 30

# Verify the application is responding
echo "===== Verifying Application ====="
curl -sk -o /dev/null -w "HTTP Status: %{http_code}\n" https://localhost:8081

---END SNIPPET---

RATIONALE:
  - JDK 17 is used for compilation because build.gradle specifies a
    Java 17 toolchain via languageVersion = JavaLanguageVersion.of(17).
  - JDK 21 is used at runtime for the deployed application.
  - Gradle 8.13 is the version compatible with the project configuration.
  - The "|| true" after checkstyleMain prevents the build from failing
    if CheckStyle finds violations (violations are expected and reported
    via the Warnings Next Generation plugin instead).
  - The "-sk" flag on curl accepts the self-signed SSL certificate that
    the Spring Boot application uses.
  - The application is deployed to the SAME server Jenkins runs on.


================================================================================
8. POST-BUILD ACTIONS CONFIGURATION
================================================================================

After pasting the build script, configure post-build actions to visualise
JUnit and CheckStyle results via plugins:

POST-BUILD ACTION 1: JUnit Test Results
-----------------------------------------
  1. Click "+ Add post-build action"
  2. Select "Publish JUnit test result report"
  3. In the "Test report XMLs" field, paste:

       build/test-results/test/*.xml

POST-BUILD ACTION 2: CheckStyle Results (Warnings Next Generation)
--------------------------------------------------------------------
  1. Click "+ Add post-build action"
  2. Select "Record compiler warnings and static analysis results"
  3. Click "Add Tool"
  4. From the dropdown, select "CheckStyle"
  5. In the "Report file pattern" field, paste:

       build/reports/checkstyle/main.xml

  6. Click "Save"


================================================================================
9. VERIFYING A SUCCESSFUL BUILD
================================================================================

After clicking "Build Now" and the build completes with a GREEN TICK:

  1. CONSOLE OUTPUT — Click the build number > "Console Output"
     - Scroll through to verify:
       a) "BUILD SUCCESSFUL" appears after the compile/test step
       b) CheckStyle task completed (may show violations — that's OK)
       c) "HTTP Status: 200" (or 302) at the end confirms the app started
     - "Finished: SUCCESS" at the very bottom confirms the full pipeline passed

  2. JUNIT RESULTS — Click on the build number
     - Look for "Test Result" in the left sidebar or main build page
     - Click it to see which tests passed/failed and how many
     - All tests should show as PASSED (green)

  3. CHECKSTYLE RESULTS — Click on the build number
     - Look for "CheckStyle Warnings" in the left sidebar or main build page
     - Click it to see which CheckStyle rules were violated
     - This displays the specific rule names and file locations

  4. APPLICATION RUNNING — Open a browser and navigate to:

       https://<JENKINS-SERVER-IP>:8081

     - Accept the self-signed certificate warning
     - You should see the LifestyleApp login page

  SUCCESS CHECKPOINT: All four items above are confirmed.


================================================================================
10. EXERCISING THE DATABASE
================================================================================

After confirming the application is running on port 8081:

  1. Navigate to https://<JENKINS-SERVER-IP>:8081 in a browser
  2. Accept the self-signed certificate warning if prompted
  3. Log in with the pre-loaded test data credentials
  4. Add a new lifestyle metric entry (e.g. a weight or exercise record)
  5. Verify the entry appears in the list — this confirms the database
     layer (MariaDB) is functioning correctly

  SUCCESS CHECKPOINT: New data is persisted and visible after page refresh.


================================================================================
11. TOOL PATHS REFERENCE
================================================================================

These paths are set within the Jenkins pipeline build step (Section 7),
NOT as global environment variables on the server.

  JAVA_HOME (build):   /opt/java/jdk-17.0.17+10
  JAVA_HOME (runtime): /opt/java/jdk-21.0.7+6
  Gradle:              /opt/gradle/gradle-8.13/bin

  All JDK installations:
    /opt/java/jdk-17.0.17+10
    /opt/java/jdk-21.0.7+6
    /opt/java/jdk-25.0.1

  All Gradle installations:
    /opt/gradle/gradle-8.13
    /opt/gradle/gradle-8.14.3
    /opt/gradle/gradle-9.2.1

  Jenkins home:        /var/lib/jenkins
  Jenkins known_hosts: /var/lib/jenkins/.ssh/known_hosts
  Application log:     /var/log/server.log
  Initial admin pass:  /var/lib/jenkins/secrets/initialAdminPassword

  Verification commands (via SSH if needed):
    which java         → should report /usr/bin/java (system JRE 21)
    which javac        → should report nothing (NULL — no system JDK)
    ls /opt/java/      → should show 3 JDK directories (17x, 21x, 25x)
    ls /opt/gradle/    → should show 3 Gradle directories


================================================================================
12. VIDEO EVIDENCE TIMESTAMPS
================================================================================

  NOTE: Fill in the timestamps below after recording the Panopto video.
  These help the examiner quickly locate key evidence.

  Jenkins Video (C24053582_Jenkins):

    Section                                         Timestamp
    ------------------------------------------      ----------
    SSH to get initialAdminPassword                  __m__s
    Unlock Jenkins & install suggested plugins       __m__s
    Create admin user                                __m__s
    Install Warnings Next Generation plugin          __m__s
    Create Freestyle job (lifestyleapp)               __m__s
    Configure Git SCM + credentials                  __m__s
    Set branch to */development                      __m__s
    Configure Poll SCM trigger (H/5 * * * *)         __m__s
    Paste build step shell script                    __m__s
    Configure JUnit post-build action                __m__s
    Configure CheckStyle post-build action           __m__s
    Click Build Now                                  __m__s
    Console Output — BUILD SUCCESSFUL                __m__s
    Console Output — HTTP Status 200/302             __m__s
    JUnit plugin report (test results visualised)    __m__s
    CheckStyle plugin report (violations visualised) __m__s
    Application running on port 8081                 __m__s
    Exercise database (add/retrieve record)          __m__s


================================================================================
13. RATIONALE FOR KEY DEPLOYMENT CHOICES
================================================================================

  CHOICE                          RATIONALE
  -----                           ---------
  JDK 17 for compilation          The build.gradle specifies
                                  languageVersion = JavaLanguageVersion.of(17)
                                  via the Java toolchain. This ensures the
                                  source is compiled to Java 17 bytecode.

  JDK 21 for runtime              The application runs on JDK 21 for access
                                  to the latest LTS features and performance
                                  improvements while maintaining backward
                                  compatibility with Java 17 compiled code.

  Gradle 8.13                     This is the Gradle version compatible with
                                  the project's gradle-wrapper.properties
                                  configuration.

  Poll SCM (H/5 * * * *)          Checks the Git repository every 5 minutes
                                  for changes. The "H" hash distributes
                                  polling load evenly across Jenkins. This
                                  satisfies the assessment requirement for
                                  an automatic build trigger on code change.

  Freestyle project (not Pipeline) Simpler configuration for a single-stage
                                  build, with native support for post-build
                                  action plugins (JUnit, Warnings NG).

  Warnings Next Generation        Chosen for CheckStyle visualisation as it
                                  is the modern replacement for the deprecated
                                  CheckStyle plugin. It supports multiple
                                  static analysis tools in a single plugin.

  Firewall (ports 8080 + 8081)    Only the required ports are opened —
                                  8080 for Jenkins and 8081 for the deployed
                                  application. The firewall is NOT disabled.

  No chmod 777                    All file permissions use the minimum
                                  required access (e.g. chmod 600 for keys,
                                  chmod 644 for known_hosts).

  Jenkins as system service        Installed via the official Jenkins RPM
                                  repository and managed by systemd. The
                                  service is both enabled (starts on boot)
                                  and started during provisioning.

  MariaDB (not H2)                 The assessment requires a persistent
                                  on-disk database. H2 is only permitted
                                  for testing purposes.


================================================================================
14. TROUBLESHOOTING
================================================================================

  PROBLEM                              SOLUTION
  -------                              --------
  "Unlock Jenkins" not appearing       Wait 1-2 minutes for Jenkins to
                                       fully start. Check:
                                       sudo systemctl status jenkins

  Red error under Git repo URL         Credentials not yet added. Follow
                                       Step 4 in Section 6 to add the SSH
                                       key credential with username "git".

  "Host key verification failed"       The known_hosts file may be missing.
                                       SSH in and run:
                                       sudo cat /var/lib/jenkins/.ssh/known_hosts
                                       If empty, run:
                                       ssh-keyscan git.cardiff.ac.uk | sudo tee
                                         /var/lib/jenkins/.ssh/known_hosts

  Build fails: JAVA_HOME invalid       Check ls /opt/java/ to verify the
                                       exact folder names match the paths
                                       in the build script (Section 7).

  HTTP Status: 000 after deploy        The JAR was not built (likely a test
                                       failure). Check Console Output for
                                       "BUILD FAILED" and fix the failing
                                       tests before re-building.

  Tests fail with SQL errors           Tests use @ActiveProfiles("test")
                                       which runs against H2 in-memory DB.
                                       Ensure application-test.properties
                                       has: spring.sql.init.mode=never

  CheckStyle: "[analysis] Skipping"    This occurs when the overall build
                                       result is FAILURE. Fix the build
                                       errors first — CheckStyle reporting
                                       only runs on successful builds.

  App not accessible on port 8081      Check the firewall allows 8081:
                                       sudo firewall-cmd --list-ports
                                       Should show: 8080/tcp 8081/tcp


================================================================================
  END OF README
================================================================================