package ExternalSystems {
    doc /* The systems around the provisioner that it does not own. */

    part def GristHomeDb {
        doc /* The Grist home SQLite database, on a volume shared with the Grist server. */
    }

    part def GristServer {
        doc /* The Grist server and its HTTP API, used in team site mode. */
    }

    part def PrivacyFenceServer {
        doc /* The client of the provisioning HTTP API. It calls the provisioner and is never called by it. */
    }

    dependency from PrivacyFenceServer to ProvisionerCore::HttpApi;
}
