================================================================================
  JENKINS SERVER README — CM6212 Individual CI/CD Pipeline Assessment
  Student: Steffan (C24053582) | Team 13 — LifestyleApp
================================================================================

TABLE OF CONTENTS
-----------------
  1.  Terraform Deployment
  2.  Pre-Installed Software Summary
  3.  Accessing Jenkins for the First Time
  4.  GitLab Deploy Key Setup
  5.  Repository URL (Copy-Paste Ready)
  6.  Jenkins Pipeline Configuration — Step-by-Step
  7.  Verifying a Successful Build
  8.  Exercising the Database
  9.  Tool Paths Reference
  10. Video Evidence Timestamps
  11. Rationale for Key Deployment Choices
  12. Troubleshooting

================================================================================
QUICK REFERENCE (Copy-Paste Block)
================================================================================

  GitLab Repository URL:
    git@git.cardiff.ac.uk:c24053582/team_13_lifestyle_app.git

  Branch to build:
    */development

  Deploy Key Commands (run via SSH on Jenkins VM):
    Public key:   sudo cat /var/lib/jenkins/deploy_key.pub
    Private key:  sudo cat /var/lib/jenkins/deploy_key

  Jenkins Plugins to Install:
    Warnings Next Generation, GitLab

  JUnit Report Path:
    build/test-results/test/*.xml

  CheckStyle Report Path:
    build/reports/checkstyle/main.xml

  Initial Admin Password:
    sudo cat /var/lib/jenkins/secrets/initialAdminPassword

  Full Execute Shell script:
    See Section 6, Step 6.

================================================================================
1. TERRAFORM DEPLOYMENT
================================================================================

This section assumes a working Terraform installation and a working
Azure DevTest Labs system with no existing instances.

  PRE-REQUISITES:
    - Connected to the Cardiff University VPN
    - Authenticated with Azure CLI (az login --use-device-code)
    - PowerShell open in the Terraform directory containing the .tf files
    - cloud.key file present in the Keys directory

  STEP 1: Initialise Terraform
  -----------------------------
    Open PowerShell and navigate to the Terraform directory, then run:

      terraform init

    SUCCESS CHECKPOINT: You should see "Terraform has been successfully
    initialized!" in green text at the bottom of the output.

  STEP 2: Preview the Deployment Plan
  -------------------------------------
    Run:

      terraform plan

    SUCCESS CHECKPOINT: The output should end with "Plan: 2 to add,
    0 to change, 0 to destroy." This confirms both VMs (Project and
    Jenkins) will be created.

  STEP 3: Deploy the VMs
  -----------------------
    Run:

      terraform apply

    When prompted, type "yes" and press Enter.

    NOTE: Provisioning takes approximately 15-20 minutes. Terraform
    will display progress lines showing "Still creating..." with
    elapsed time. Do not interrupt this process.

    SUCCESS CHECKPOINT: The output ends with "Apply complete! Resources:
    2 added, 0 changed, 0 destroyed." followed by an Outputs block
    showing the SSH commands for both servers.

  STEP 4: Note the Jenkins Server IP Address
  --------------------------------------------
    After terraform apply completes, the output displays:

      jenkins_server = "ssh -i cloud.key adminuser@<IP_ADDRESS>"
      project_server = "ssh -i cloud.key adminuser@<IP_ADDRESS>"

    Note the Jenkins server IP address (the 10.x.x.x address on the
    jenkins_server line). This IP is referred to as <JENKINS-IP>
    throughout the rest of this readme.

  STEP 5: Wait for Provisioning Scripts to Complete
  ---------------------------------------------------
    Terraform creates the VMs, but the shell provisioning scripts
    continue to run in the background after terraform apply finishes.
    Wait approximately 5 minutes after terraform apply completes
    before attempting to access Jenkins.

    To verify that Jenkins is ready, SSH into the server and check:

      ssh -i cloud.key adminuser@<JENKINS-IP>
      sudo systemctl status jenkins

    SUCCESS CHECKPOINT: The output should show "active (running)" in
    green. If it shows "activating" or the service is not found, wait
    a few more minutes and check again.

    Type "exit" to leave the SSH session before continuing.

================================================================================
2. PRE-INSTALLED SOFTWARE SUMMARY
================================================================================

  The shell script (jenkins-vm-script.sh) automatically installs all of
  the following. No manual installation is required.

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

  Verification Commands (via SSH — for reference only):
    which java         → /usr/bin/java (system JRE 21 for Jenkins)
    which javac        → returns nothing (no system JDK on PATH)
    ls /opt/java/      → jdk-17.0.17+10  jdk-21.0.7+6  jdk-25.0.1
    ls /opt/gradle/    → gradle-8.13  gradle-8.14.3  gradle-9.2.1

================================================================================
3. ACCESSING JENKINS FOR THE FIRST TIME
================================================================================

  1. Open a browser and navigate to:

       http://<JENKINS-IP>:8080

     (Replace <JENKINS-IP> with the IP address from Section 1, Step 4.)

  2. The "Unlock Jenkins" screen should appear.

     NOTE: If the page does not load, wait 1-2 minutes for Jenkins to
     fully start. You can verify by SSH-ing in and running:
       sudo systemctl status jenkins

  3. SSH into the server to retrieve the initial admin password:

       ssh -i cloud.key adminuser@<JENKINS-IP>
       sudo cat /var/lib/jenkins/secrets/initialAdminPassword

     Copy the password string that is displayed.

  SUCCESS CHECKPOINT: You should see a long alphanumeric string
  (e.g. "a1b2c3d4e5f6..."). This is the one-time admin password.

================================================================================
4. GITLAB DEPLOY KEY SETUP
================================================================================

The provisioning script generates a fresh SSH deploy key on every
terraform apply. The key cannot be hardcoded — it must be retrieved
and added to GitLab before configuring Jenkins.

  1. SSH into the Jenkins VM (if not already connected):

       ssh -i cloud.key adminuser@<JENKINS-IP>

  2. Get the public key:

       sudo cat /var/lib/jenkins/deploy_key.pub

     Copy the entire output (starts with "ssh-rsa" or "ssh-ed25519").

  3. Go to GitLab in a browser:

       git.cardiff.ac.uk > c24053582/team_13_lifestyle_app >
       Settings > Repository > Deploy Keys

  4. Click "Add new key"

       Title: jenkins-deploy
       Key:   <paste the public key output from step 2>

  5. Tick "Grant write permissions to this key"

  6. Click "Add key"

  SUCCESS CHECKPOINT: The key appears in the "Enabled deploy keys"
  list on the Deploy Keys page with the title "jenkins-deploy".

================================================================================
5. REPOSITORY URL (COPY-PASTE READY)
================================================================================

  git@git.cardiff.ac.uk:c24053582/team_13_lifestyle_app.git

  Branch: development

================================================================================
6. JENKINS PIPELINE CONFIGURATION — STEP-BY-STEP
================================================================================

STEP 1: Initial Setup
---------------------
  1. Paste the initial admin password (from Section 3) and click
     "Continue"
  2. Click "Install Suggested Plugins" — wait for all plugins to
     finish installing (progress bars will appear for each plugin)
  3. Create an admin user:

       Username:  admin
       Password:  admin
       Full name: Admin
       Email:     admin@admin.com

  4. Accept the default Jenkins URL and click "Save and Finish"
  5. Click "Start using Jenkins"

  SUCCESS CHECKPOINT: The Jenkins dashboard loads with the message
  "Welcome to Jenkins!" and an empty job list. The top-left should
  show the Jenkins logo and "Dashboard" heading.


STEP 2: Install Additional Plugins
------------------------------------
  1. Go to: Manage Jenkins > Plugins > Available plugins
  2. In the search box, type "Warnings" and tick:

       Warnings Next Generation

     This is the modern plugin for CheckStyle visualisation (it
     replaces the deprecated standalone CheckStyle plugin).

  3. Clear the search box, type "GitLab" and tick:

       GitLab

     This plugin enables webhook-triggered builds from GitLab
     pushes, avoiding the need to disable CSRF protection.

  4. Click "Install"
  5. Wait for both plugins to show a green tick (indicating success)
  6. Return to the Jenkins dashboard (click the Jenkins logo top-left)

  SUCCESS CHECKPOINT: Go to Manage Jenkins > Plugins > Installed plugins.
  Search for "Warnings Next Generation" — it should appear in the list.
  Search for "GitLab" — it should also appear. Both should show as
  "Enabled" (ticked).


STEP 3: Create Freestyle Job
-----------------------------
  1. From the Jenkins dashboard, click "Create a job"
     (or "+ New Item" in the left sidebar)
  2. Enter the job name:

       lifestyleapp

  3. Select "Freestyle project"
  4. Click "OK"

  SUCCESS CHECKPOINT: The job configuration page loads with tabs
  for General, Source Code Management, Triggers, etc.


STEP 4: Configure Source Code Management (Git)
-----------------------------------------------
  1. On the job configuration page, scroll to "Source Code Management"
  2. Select "Git"
  3. In the "Repository URL" field, paste:

       git@git.cardiff.ac.uk:c24053582/team_13_lifestyle_app.git

  4. A red error will appear saying "Failed to connect to repository"
     — this is expected because no SSH credentials have been added yet.

  5. Under "Credentials", click "+ Add" > "Jenkins"
  6. In the "Kind" dropdown, select:

       SSH Username with private key

  7. Set the "Username" field to:

       git

  8. Under "Private Key", select "Enter directly"
  9. Click "Add"
  10. Paste the full deployment private key. To retrieve it, run this
      command on the Jenkins VM via SSH:

        sudo cat /var/lib/jenkins/deploy_key

      Copy the ENTIRE output including the "-----BEGIN OPENSSH
      PRIVATE KEY-----" and "-----END OPENSSH PRIVATE KEY-----"
      markers.

  11. Click "Add" to save the credential
  12. Back in the "Credentials" dropdown, select the "git" credential
      you just created

  SUCCESS CHECKPOINT: The red error text under the Repository URL
  disappears completely. If it remains, the key was not pasted
  correctly — try removing and re-adding the credential.

  13. Scroll down to "Branches to build" and change the Branch
      Specifier from */master to:

        */development


STEP 5: Configure Build Trigger (GitLab Webhook)
-------------------------------------------------
  This step configures Jenkins to automatically build whenever code
  is pushed to the GitLab repository, using the GitLab plugin's
  native webhook support. This approach is more secure than Poll SCM
  because it uses a secret token for authentication and does not
  require disabling CSRF protection or granting anonymous permissions.

  1. Scroll to the "Build Triggers" section
  2. Tick "Build when a change is pushed to GitLab"
     A webhook URL will appear, e.g.:

       http://<JENKINS-IP>:8080/project/lifestyleapp

  3. Under "Enabled GitLab triggers", ensure "Push Events" is ticked
  4. Untick "Approved Merge Requests (EE-only)" and "Comments" if
     they are ticked
  5. Click "Advanced..." (under the GitLab trigger section, NOT the
     one under Source Code Management)
  6. Scroll down and click "Generate" next to the "Secret token" field
  7. A token string will appear — copy it to the clipboard
  8. Click "Save" at the bottom of the page to save the job config

  Now configure the webhook on the GitLab side:

  9. Go to GitLab in a browser:

       git.cardiff.ac.uk > c24053582/team_13_lifestyle_app >
       Settings > Webhooks

  10. Click "Add new webhook"
  11. Set the URL to:

        http://<JENKINS-IP>:8080/project/lifestyleapp

      (Replace <JENKINS-IP> with the actual Jenkins server IP.)

  12. Paste the secret token (from step 7) into the "Secret token" field
  13. Under "Trigger", select "Push events" only
  14. Untick "Enable SSL verification" (the Jenkins server uses HTTP)
  15. Click "Add webhook"
  16. Click "Test" > "Push events" to verify it triggers a build

  SUCCESS CHECKPOINT: After clicking "Test" in GitLab, go back to
  Jenkins. Click the Jenkins logo to return to the dashboard. Under
  the "lifestyleapp" job, you should see a new build appear in the
  "Build History" section (it will fail at this point because no
  build step has been configured yet — that is expected).


STEP 6: Add Build Step (Execute Shell)
----------------------------------------
  1. On the Jenkins dashboard, click "lifestyleapp" to open the job
  2. Click "Configure" in the left sidebar
  3. Scroll down to "Build Steps"
  4. Click "Add build step" > "Execute Shell"
  5. Paste the ENTIRE shell script below into the command field.

     IMPORTANT: Copy from the line "#!/bin/bash" down to and
     including the line that reads "# === END OF EXECUTE SHELL
     SCRIPT ===" — do NOT paste anything beyond that marker.

- - - - - - - - COPY FROM HERE - - - - - - - -

#!/bin/bash
BUILD_ID=dontKillMe
JENKINS_NODE_COOKIE=dontKillMe

# ============================================================
# CI/CD Build Script for LifestyleApp (Jenkins Execute Shell)
# Compiles, tests (JUnit), inspects (CheckStyle), and deploys
# ============================================================

# --- COMPILATION STAGE ---
# Set JAVA_HOME to JDK 17 for building.
# The build.gradle specifies languageVersion = JavaLanguageVersion.of(17)
# via the Java toolchain, so JDK 17 is required for compilation.
export JAVA_HOME=/opt/java/jdk-17.0.17+10
export PATH=$JAVA_HOME/bin:$PATH

# Use Gradle 8.13 (matches the project's gradle-wrapper.properties)
export PATH=/opt/gradle/gradle-8.13/bin:$PATH

echo "===== Environment ====="
echo "JAVA_HOME: $JAVA_HOME"
java -version
gradle --version

# Make Gradle wrapper executable
chmod +x gradlew

# --- BUILD + TEST STAGE ---
# Clean, compile, and run JUnit tests
echo "===== Building and Running JUnit Tests ====="
./gradlew clean build --info

# --- INSPECTION STAGE ---
# Run CheckStyle code inspection
echo "===== Running CheckStyle Inspection ====="
./gradlew checkstyleMain checkstyleTest || true

# --- DEPLOYMENT STAGE ---
# Stop any previously running instance of the application
echo "===== Stopping Existing Application ====="
pkill -f 'java.*LifestyleApp' || true
sleep 5

# Switch to JDK 21 for running the application.
# JDK 21 is the latest LTS and provides runtime performance improvements
# while maintaining backward compatibility with Java 17 compiled code.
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

# === END OF EXECUTE SHELL SCRIPT ===

- - - - - - - - STOP COPYING HERE - - - - - - - -


STEP 7: Add Post-Build Actions
--------------------------------
  Still on the same configuration page, scroll down past the build
  step to the "Post-build Actions" section.

  POST-BUILD ACTION 1: JUnit Test Results
  -----------------------------------------
    1. Click "Add post-build action"
    2. Select "Publish JUnit test result report"
    3. In the "Test report XMLs" field, paste:

         build/test-results/test/*.xml

    This tells Jenkins where to find the JUnit XML output files
    generated by Gradle during the test phase. The JUnit plugin
    will parse these files and display a visual test results report.

  POST-BUILD ACTION 2: CheckStyle Results (Warnings Next Generation)
  --------------------------------------------------------------------
    1. Click "Add post-build action"
    2. Select "Record compiler warnings and static analysis results"
    3. Click "Add Tool"
    4. From the dropdown, select "CheckStyle"
    5. In the "Report File Pattern" field, paste:

         build/reports/checkstyle/main.xml

    This tells the Warnings Next Generation plugin where to find the
    CheckStyle XML report. It will parse the file and display a visual
    report showing which CheckStyle rules were violated and in which
    files.


STEP 8: Save and Run First Build
----------------------------------
  1. Click "Save" at the bottom of the configuration page
  2. Click "Build Now" in the left sidebar
  3. A new build will appear under "Build History" (e.g. #1 or #2)
  4. Click on the build number > "Console Output" to watch the build
     progress in real time

  SUCCESS CHECKPOINT: The console output should show:
    - "BUILD SUCCESSFUL" after the compile/test stage
    - CheckStyle tasks completing (may report violations — that is OK)
    - "HTTP Status: 200" or "HTTP Status: 302" confirming the app started
    - "Finished: SUCCESS" as the very last line

  The build should complete with a GREEN TICK (blue circle) next to
  the build number. A RED CROSS (red circle) indicates a failure —
  check the Console Output for error details.

================================================================================
7. VERIFYING A SUCCESSFUL BUILD
================================================================================

After the build completes with a GREEN TICK, verify all four pipeline
outputs:

  1. CONSOLE OUTPUT
  -----------------
     Click the build number (e.g. #1) > "Console Output"
     Scroll through and confirm:

       a) "BUILD SUCCESSFUL" appears after the compile/test stage
          — this means compilation and all JUnit tests passed.

       b) "checkstyleMain" and "checkstyleTest" tasks completed
          — violations may be reported, which is expected.

       c) "HTTP Status: 200" (or 302) near the end
          — this confirms the Spring Boot app started successfully.

       d) "Finished: SUCCESS" as the final line
          — this confirms the entire pipeline completed without error.


  2. JUNIT RESULTS
  ----------------
     Go back to the build page (click the build number).
     Look for "Test Result" in the left sidebar or on the main
     build summary page.

     Click "Test Result" to open the detailed report.

     WHAT GOOD LOOKS LIKE: A summary showing the total number of
     tests run, all marked as PASSED (green). For example:
     "5 tests, 0 failures, 0 skipped" (the exact count depends
     on how many unit tests exist in the project).

     If any tests show as FAILED (red), click on the failing test
     name to see the error details.


  3. CHECKSTYLE RESULTS
  ---------------------
     Go back to the build page (click the build number).
     Look for "CheckStyle Warnings" in the left sidebar or on the
     main build summary page.

     Click "CheckStyle Warnings" to open the detailed report.

     WHAT GOOD LOOKS LIKE: A summary page showing the number of
     CheckStyle violations found, categorised by priority (High,
     Normal, Low). Clicking into the report shows the specific
     rule names (e.g. "MagicNumber", "JavadocMethod") and the
     file locations where violations occurred. Having violations
     here is expected and acceptable — it confirms that CheckStyle
     ran and produced output.


  4. APPLICATION RUNNING
  ----------------------
     Open a new browser tab and navigate to:

       https://<JENKINS-IP>:8081

     The browser will show a security warning about the self-signed
     certificate. Click "Advanced" > "Proceed to <JENKINS-IP>"
     (or "Accept the Risk" depending on browser).

     WHAT GOOD LOOKS LIKE: The LifestyleApp login page loads,
     showing a login form with email and password fields.

  SUCCESS CHECKPOINT: All four items above are confirmed — console
  output shows SUCCESS, JUnit shows all tests passed, CheckStyle
  shows a violations report, and the app is accessible on port 8081.

================================================================================
8. EXERCISING THE DATABASE
================================================================================

This section confirms the database layer (MariaDB) is functioning
correctly by adding and retrieving a record through the application.

  1. Navigate to the application in a browser:

       https://<JENKINS-IP>:8081

  2. Accept the self-signed certificate warning if prompted

  3. Log in with the pre-loaded test data credentials:

       Email:    cjrogers18@outlook.com
       Password: password

  4. Once logged in, navigate to a section of the application that
     allows data entry (e.g. adding a new lifestyle metric such as
     a weight or exercise record)

  5. Add a new entry with sample data and click Save

  6. Verify the new entry appears in the list on the page

  7. Refresh the page (F5) to confirm the data persists after reload
     — this proves the record was saved to the MariaDB database on
     disk, not just held in memory

  SUCCESS CHECKPOINT: The newly added record is visible both
  immediately after saving and after refreshing the page.

================================================================================
9. TOOL PATHS REFERENCE
================================================================================

These paths are set within the Jenkins pipeline build step (Section 6,
Step 6). They are NOT set as global environment variables on the server.
This is intentional — the build script controls exactly which JDK and
Gradle version is used at each stage of the pipeline.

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
  Deploy key (public): /var/lib/jenkins/deploy_key.pub
  Deploy key (private):/var/lib/jenkins/deploy_key
  Known hosts:         /etc/ssh/ssh_known_hosts
  Application log:     /var/log/server.log
  Initial admin pass:  /var/lib/jenkins/secrets/initialAdminPassword

================================================================================
10. VIDEO EVIDENCE TIMESTAMPS
================================================================================

  NOTE: Fill in the timestamps below after recording the Panopto video.
  These help the examiner quickly locate key evidence.

  Jenkins Video (C24053582_Jenkins):

    Section                                         Timestamp
    ------------------------------------------      ----------
    SSH to get initialAdminPassword                  __m__s
    Unlock Jenkins & install suggested plugins       __m__s
    Create admin user                                __m__s
    Install Warnings Next Generation + GitLab        __m__s
    Create Freestyle job (lifestyleapp)              __m__s
    Configure Git SCM + SSH credential               __m__s
    Set branch to */development                      __m__s
    Configure GitLab webhook trigger + secret token  __m__s
    Add webhook in GitLab + test push event           __m__s
    Paste Execute Shell build script                 __m__s
    Configure JUnit post-build action                __m__s
    Configure CheckStyle post-build action           __m__s
    Click Build Now                                  __m__s
    Console Output — BUILD SUCCESSFUL                __m__s
    Console Output — HTTP Status 200/302             __m__s
    JUnit plugin report (test results visualised)    __m__s
    CheckStyle plugin report (violations visualised) __m__s
    Application running on port 8081                 __m__s
    Exercise database (login + add/retrieve record)  __m__s

================================================================================
11. RATIONALE FOR KEY DEPLOYMENT CHOICES
================================================================================

  CHOICE                          RATIONALE
  -----                           ---------

  JDK 17 for compilation          The build.gradle specifies
                                  languageVersion = JavaLanguageVersion.of(17)
                                  via the Java toolchain. JDK 17 is required
                                  to compile the source to Java 17 bytecode.

  JDK 21 for runtime              The application runs on JDK 21 (latest LTS)
                                  for performance improvements while maintaining
                                  backward compatibility with Java 17 bytecode.

  Gradle 8.13                     Matches the version specified in the project's
                                  gradle-wrapper.properties file, ensuring build
                                  reproducibility.

  GitLab Webhook Trigger          Uses the GitLab plugin's native webhook support
  (not Poll SCM)                  to trigger builds on push events. A secret token
                                  authenticates the webhook, avoiding the need to
                                  disable CSRF protection or grant anonymous build
                                  permissions — both of which would be security
                                  risks.

  Freestyle project               Simpler configuration for a single-stage build
  (not Pipeline)                  with native support for post-build action plugins
                                  (JUnit, Warnings Next Generation).

  Warnings Next Generation        The modern replacement for the deprecated
                                  standalone CheckStyle plugin. Supports multiple
                                  static analysis tools in a single plugin.

  Firewall (8080 + 8081 only)     Only the two required ports are opened — 8080
                                  for Jenkins and 8081 for the deployed application.
                                  The firewall is NOT disabled.

  No chmod 777                    All file permissions use the minimum required
                                  access (e.g. chmod 600 for private keys,
                                  chmod 644 for known_hosts).

  Jenkins as system service       Installed via the official Jenkins RPM repository
                                  and managed by systemd. The service is both
                                  enabled (starts on boot) and started during
                                  provisioning, so Jenkins survives VM reboots.

  MariaDB (not H2)                The assessment requires a persistent on-disk
                                  database. H2 is only permitted for testing
                                  purposes (used via @ActiveProfiles("test")
                                  in unit tests with spring.sql.init.mode=never).

  BUILD_ID & JENKINS_NODE_COOKIE  Set to "dontKillMe" at the top of the Execute
                                  Shell script. Without these, Jenkins terminates
                                  all child processes (including the deployed
                                  Spring Boot application) when the build step
                                  completes.

  Deploy key in /var/lib/jenkins  Stored in the Jenkins home directory rather than
                                  a .ssh subdirectory to avoid needing additional
                                  directory permissions. The private key is added
                                  to Jenkins via the credentials UI (SSH Username
                                  with Private Key), not via SSH config.

  ssh-keyscan in provisioning     The shell script runs ssh-keyscan for
                                  git.cardiff.ac.uk and writes the result to
                                  /etc/ssh/ssh_known_hosts during provisioning.
                                  This prevents "Host key verification failed"
                                  errors when Jenkins clones the repository.

  dnf upgrade --exclude=          The provisioning script excludes WALinuxAgent
  WALinuxAgent*                   from system upgrades. Upgrading this package
                                  mid-provisioning on Azure DevTest Labs causes
                                  the agent to restart, which kills the running
                                  script and leaves the VM in a broken state.

================================================================================
12. TROUBLESHOOTING
================================================================================

  PROBLEM                              SOLUTION
  -------                              --------

  Jenkins page not loading             Wait 1-2 minutes after provisioning
  on port 8080                         completes for Jenkins to fully start.
                                       Verify via SSH:
                                         sudo systemctl status jenkins
                                       Look for "active (running)" in green.

  "Unlock Jenkins" screen not          The Jenkins service may still be
  appearing                            starting. Check the status as above.
                                       If it shows "failed", check logs:
                                         sudo journalctl -u jenkins --no-pager

  Red error under Git repo URL         Credentials have not been added yet.
                                       Follow Step 4 in Section 6. Ensure the
                                       username is set to "git" (not "jenkins"
                                       or anything else) and the full private
                                       key including BEGIN/END markers is pasted.

  Red error remains after adding       The private key may have been pasted
  credentials                          incorrectly. Remove the credential and
                                       re-add it, ensuring no extra whitespace
                                       or missing characters. Re-run:
                                         sudo cat /var/lib/jenkins/deploy_key
                                       and copy the output carefully.

  "Host key verification failed"       The known_hosts file may be missing or
                                       incomplete. Check via SSH:
                                         cat /etc/ssh/ssh_known_hosts
                                       If empty or missing, run:
                                         sudo ssh-keyscan git.cardiff.ac.uk | \
                                           sudo tee -a /etc/ssh/ssh_known_hosts

  Build fails: "JAVA_HOME is           Check that /opt/java/ contains the
  invalid"                             expected directories via SSH:
                                         ls /opt/java/
                                       The exact folder names must match the
                                       paths in the build script (Section 6).

  HTTP Status: 000 after deploy        The JAR was not built successfully
                                       (likely a test failure in the build
                                       stage). Check Console Output for
                                       "BUILD FAILED" and review the error.

  Tests fail with SQL/database         Tests use @ActiveProfiles("test") which
  errors                               runs against an H2 in-memory database.
                                       Ensure application-test.properties has:
                                         spring.sql.init.mode=never
                                       This prevents data.sql from running
                                       against the H2 test database.

  CheckStyle shows "[analysis]         This occurs when the overall build
  Skipping..." in Console Output       result is FAILURE. CheckStyle reporting
                                       only runs on successful builds. Fix the
                                       build errors first, then re-build.

  App not accessible on port 8081      Check the firewall allows port 8081:
                                         sudo firewall-cmd --list-ports
                                       Expected output: 8080/tcp 8081/tcp
                                       If 8081 is missing, add it:
                                         sudo firewall-cmd --add-port=8081/tcp \
                                           --permanent
                                         sudo firewall-cmd --reload

  Webhook test returns 403 or          Ensure the secret token in GitLab matches
  "Invalid token"                      the one generated in Jenkins (Section 6,
                                       Step 5). If unsure, generate a new token
                                       in Jenkins and update the GitLab webhook.

  Application crashes with             The data.sql file uses INSERT IGNORE INTO
  "Duplicate entry" SQL error          to prevent duplicate key errors on
                                       repeated deployments. If this error
                                       appears, check that the data.sql file
                                       has been updated with INSERT IGNORE.

================================================================================
  END OF README
================================================================================