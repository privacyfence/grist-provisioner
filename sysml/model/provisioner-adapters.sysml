package ProvisionerAdapters {
    doc /* The adapters that reach storage and the Grist server on behalf of the core. */

    part def GristHomeStore {
        doc /* Reads and writes the API credential column of the Grist home database and checks that the database has the expected schema. */
    }

    part def StateStore {
        doc /* The provisioner's own SQLite database. It holds the hashed provisioning credentials, the account links and the managed credentials. */
    }

    part def GristTeamClient {
        doc /* A small HTTP client of the Grist server. It checks and adds members of the team site. */
    }

    dependency from GristHomeStore to ExternalSystems::GristHomeDb;
    dependency from GristTeamClient to ExternalSystems::GristServer;
}
