# Run profiles

## Step 1: Create the run profiles

Open **Configure Run Profiles** for the Okta management agent and create these profiles:

* Full Import using a **Full Import (Stage Only)** step
* Delta Import using a **Delta Import (Stage Only)** step
* Export using an **Export** step
* Full Synchronization using a **Full Synchronization** step
* Delta Synchronization using a **Delta Synchronization** step

Give each run profile a name that clearly identifies its operation.

The example below shows the completed import and synchronization profiles. Make sure the management agent also has the **Export** profile described above before configuring the run schedule.

![Import and synchronization run profiles for the Okta management agent.](../images/v3/mim-run-profiles.png)

## Step 2: Complete the initial run

1. Run Full Import.
2. Review import errors, object counts, and disconnectors.
3. Run Full Synchronization.
4. Review joins, projections, deletions, and pending exports.
5. Run Export after the pending changes have been reviewed.
6. Run Delta Import and Delta Synchronization to confirm the exports.

A Delta Import cannot run until a successful Full Import has established its starting point.

## Step 3: Configure the normal schedule

A common run sequence is:

1. Delta Import
2. Delta Synchronization
3. Export
4. Delta Import
5. Delta Synchronization

Adjust the order and frequency to match the MIM solution.

## Step 4: Schedule a periodic full import

Schedule a periodic Full Import and Full Synchronization. Delta Import cannot detect an object after it has been permanently deleted from Okta.

Review pending exports after a Full Synchronization before exporting them.

After creating the profiles, return to [Getting started](../installation/getting-started.md#step-6-run-the-first-import) for the first controlled import and synchronization.
