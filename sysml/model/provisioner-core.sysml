package ProvisionerCore {
    doc /* The provisioner's own logic: entry point, HTTP surface, account rules and configuration. */

    port def ProvisioningApi {
        doc /* The HTTP interface that PrivacyFence calls to link, issue for and release accounts. */
    }

    part def ProvisionerCli {
        doc /* The command line entry point and composition root. It builds the other parts, runs the web server and the expiry loop, and offers the operator commands. */
    }

    part def HttpApi {
        doc /* The Starlette application. It authenticates each call and maps it to the Provisioner. */
        port api : ProvisioningApi;
    }

    part def Provisioner {
        doc /* The core rules. It links external accounts to Grist users, issues, adopts and releases credentials, expires them on schedule and writes the audit lines. */
    }

    part def Settings {
        doc /* The configuration, read and validated once from the environment. */
    }

    dependency from ProvisionerCli to HttpApi;
    dependency from ProvisionerCli to Provisioner;
    dependency from ProvisionerCli to Settings;
    dependency from ProvisionerCli to ProvisionerAdapters::GristHomeStore;
    dependency from ProvisionerCli to ProvisionerAdapters::StateStore;
    dependency from ProvisionerCli to ProvisionerAdapters::GristTeamClient;
    dependency from ProvisionerCli to ExternalSystems::GristHomeDb;
    dependency from HttpApi to Provisioner;
    dependency from HttpApi to ProvisionerAdapters::StateStore;
    dependency from Provisioner to Settings;
    dependency from Provisioner to ProvisionerAdapters::GristHomeStore;
    dependency from Provisioner to ProvisionerAdapters::StateStore;
    dependency from Provisioner to ProvisionerAdapters::GristTeamClient;
}
