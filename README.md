# FeedbackHub

[![Build](https://github.com/sivaprasadreddy/feedback-hub/actions/workflows/ci.yml/badge.svg)](https://github.com/sivaprasadreddy/feedback-hub/actions/workflows/ci.yml)
[![Coverage](https://sonarcloud.io/api/project_badges/measure?project=sivaprasadreddy_feedback-hub&metric=coverage)](https://sonarcloud.io/summary/new_code?id=sivaprasadreddy_feedback-hub)
[![Maintainability Rating](https://sonarcloud.io/api/project_badges/measure?project=sivaprasadreddy_feedback-hub&metric=sqale_rating)](https://sonarcloud.io/summary/new_code?id=sivaprasadreddy_feedback-hub)

A feedback management platform where an organization can provide their employees with a private space to:

* Express feedback, opinions, suggestions, concerns, or ideas.
* Participate in discussions through replies.
* Post or reply using their identity or anonymously.
* Upvote/downvote messages and replies.
* Discover popular and recent discussions.
* Understand the tone of each message through AI-powered sentiment analysis.
* Organize messages with relevant topics identified automatically by AI.
* Keep discussions clean by detecting potentially spammy replies.
* Allow administrators to moderate users, messages, and replies.

![FeedbackHub](feedbackhub.png)

## Tech Stack

* **Backend:** Java, Spring Boot, Spring MVC, Bean Validation, and Spring Boot Actuator
* **Architecture:** Spring Modulith
* **AI:** Spring AI with Ollama and OpenAI
* **Security:** Spring Security and Thymeleaf Spring Security integration
* **Data:** Spring Data JPA, Hibernate, PostgreSQL, and Flyway
* **Email:** Spring Mail and Mailpit
* **Frontend:** Thymeleaf, Thymeleaf Layout Dialect, HTMX, Tailwind CSS 4, Font Awesome, and WebJars
* **Developer tooling:** Spring Boot DevTools, Docker Compose, BootUI, Maven, and Spotless
* **Testing:** JUnit 5, Spring Boot Test, Spring Modulith Test, Testcontainers, Awaitility, ArchUnit, Taikai, and Spring Test Profiler
* **Code quality:** JaCoCo and SonarQube

## Azure landing zone

The architect runs the S3 and GitHub state-access bootstrap in `infra/aws` and the Azure subscription and governance setup in `infra/azure/shared/governance`. Infrastructure CI tests both roots. Its deployment job applies the hub, the management and workload spokes, and their peerings from `infra/azure/shared/networking`.

The [dev tags](infra/azure/dev-tags.json) supply `Application`, `Environment`, and `Owner`. Platform owns shared connectivity. Feedback Hub and Helpdesk each own their application resources.

Each application owns one subscription-level budget in its [Feedback Hub](infra/azure/feedbackhub/cost.tf) or [Helpdesk](infra/azure/helpdesk/cost.tf) Terraform state. Set the workload subscription ID and `budget_start_month` (YYYY-MM) to enable it. `monthly_budget` defaults to 10 in the subscription billing currency. The original Connectivity subscription bills in EUR. Confirm the currency of each new subscription. Supply `budget_alert_emails` or use the default subscription Owner recipients. Actual spend triggers email at 50%, 80%, and 100%, and forecast spend at 80% and 100%. Budget emails add no Azure charge and resources continue to run. [Azure budget guidance](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets)

When the architect applies the subscription and governance setup, Terraform creates **Feedback Hub Dev** and **Helpdesk Dev** in the same Entra tenant using the configured MCA invoice section. Verify billing access and existing subscription IDs and aliases before the architect applies this configuration. The original subscription owns the connectivity hub and management spoke.

The setup places both subscriptions under [Workloads](infra/azure/shared/governance/workloads.tf), assigns a policy that audits missing `Owner` tags, and configures team and CI access. After Azure evaluates it, open **Azure Policy → Compliance → Audit missing Owner tags → Resource compliance**. Connectivity stays outside the group.

The Owner audit checks an explicit list of Azure resource types. When introducing a taggable resource type that should carry an `Owner` tag, include its Azure Resource Manager type in the [policy definition](infra/azure/modules/workloads/main.tf).

| Scope | Current setup | Proposed subscription boundary |
|---|---|---|
| Shared connectivity | `rg-connectivity-dev` contains the hub VNet (`10.40.0.0/16`) and management spoke (`10.30.0.0/16`). | **Connectivity subscription** owns both VNets and their reciprocal peering. The architect owns shared network changes. |
| Application | `rg-feedbackhub-dev` contains the workload VNet (`10.20.0.0/16`) and workload subnet (`10.20.1.0/24`). | **Feedback Hub subscription** hosts the workload resource group. Future application resources and their costs belong here. |
| Helpdesk | Helpdesk Dev is planned. | Start with one subscription-wide monthly budget. An optional Container Apps Consumption trial uses `rg-helpdesk-dev` in East US. |
| Connection between scopes | The hub and workload spoke have reciprocal peering within one subscription. | The same connection crosses subscriptions. Each side references the other VNet by its full Azure resource ID. |

```text
Current · one subscription
  Management spoke ◀──▶ Connectivity hub ◀──▶ Feedback Hub spoke

Target · one Entra tenant, three subscriptions
  ┌────── Connectivity subscription ──────┐       ┌── Feedback Hub subscription ──┐
  │ Management spoke ◀──▶ Connectivity hub│ ◀───▶ │ Feedback Hub spoke             │
  └───────────────────────────────────────┘       └────────────────────────────────┘

  Helpdesk Dev subscription · standalone Container Apps trial
```

Arrows represent reciprocal VNet peering. The topology has four directional peerings. Routing traffic between the two spokes would require a separate design.

**Access and delivery.** Today the architect is subscription Owner, and network CI has Network Contributor on both resource groups. The team bootstrap defines Reader for the guest developer and Contributor for the DevOps member on the workload resource group. In the target, keep those team grants at workload resource-group scope. The architect manages subscription bootstrap and access grants. Use a protected network workflow with narrowly scoped access to both VNet endpoints for cross-subscription peering. Routine workload deployments use a separate identity scoped to Feedback Hub.

**Shared networking CI.** Feature pushes and manual runs run Terraform checks. After an infrastructure PR merges into `main`, CI plans shared networking. A zero-change plan goes directly to the live topology test. For a changed plan, read the plan in the Actions log, then approve the `networking-review` deployment with the SHA-256 from the job summary as the entire review comment. CI verifies the architect’s approval and the saved file before applying it and testing topology. If the plan expires or Terraform reports it is stale, rerun **all jobs** for the merged run and review the new plan.

Restrict the `azure` and `networking-review` GitHub environments to `main`. Set the architect as required reviewer on `networking-review` and set its `NETWORK_ARCHITECT_LOGIN` variable to their GitHub login. The `azure` environment needs a randomly generated, single-line `NETWORK_PLAN_ENCRYPTION_KEY` secret. CI encrypts changed plans before uploading them and retains them for seven days.

**Cutover.** Verify destination tenant, access, provider registration and workload state ownership. Recheck the old subnet for attachments. Create the replacement spoke disconnected, then remove only the old workload peering pair and establish the new pair using full cross-subscription VNet IDs. The reused prefix requires a brief workload peering interruption. Keep the old VNet for rollback until acceptance; to roll back, disconnect the replacement and restore the old workload peering pair.

**Acceptance.** Give the destination its own state key and each directional peering a single owner. Update the live test to query both subscriptions. Verify all four peerings are Connected, that the hub and management spoke are in Connectivity, and that the workload spoke is in Feedback Hub Dev. Verify the app deployment identity is denied shared-network writes before releasing the application. Decide the first private client path, DevOps duties and release budget before adding compute.

Feedback Hub can enable its Basic registry with `enable_acr` after the destination resource group exists and recurring costs are approved. The default budget-only plan creates zero registries. With the registry enabled, `acr_storage_alert` optionally configures an email action group and storage alert, both disabled unless enabled explicitly. [Azure Container Registry pricing](https://azure.microsoft.com/en-us/pricing/details/container-registry/)

Helpdesk's `enable_smoke_test` input defaults to false. Enabling it provisions a resource group and a Consumption Container Apps environment with a pinned HTTP sample that scales from zero to one replica. Review usage costs before enabling it. PostgreSQL and RabbitMQ are deferred. [Container Apps billing](https://learn.microsoft.com/en-us/azure/container-apps/billing)

To verify a cold start after deploying the trial, get the URL with `terraform -chdir=infra/azure/helpdesk output -raw smoke_test_url` from the repository root. Request the URL once, then leave the app idle until its replica count reaches zero. Request the same URL again and verify it returns HTTP 200.

**Terraform state.** The architect manages the S3 bucket and its IAM resources from this Mac using the Git-ignored local state at `infra/aws/terraform.tfstate`. Keep that file readable only by its owner. After AWS bootstrap changes, refresh its encrypted recovery snapshot at `feedback-hub/bootstrap/aws/terraform.tfstate` in the versioned state bucket. All Azure roots use S3. Initialize the Azure subscription and governance setup from `infra/` with `terraform -chdir=azure/shared/governance init -backend-config=../../../state.s3.tfbackend`. Its state key is `platform/bootstrap/azure/terraform.tfstate`. The network foundation and each application use separate keys. Set the AWS bootstrap input `state_key` to the foundation key used by network CI.

## Prerequisites
* JDK 25
* Docker and Docker Compose
* [Ollama](https://ollama.com/) with [qwen3:8b](https://ollama.com/library/qwen3) model
* Your favourite IDE (Recommended: [IntelliJ IDEA](https://www.jetbrains.com/idea/))

Follow the [Installation Guide](docs/installation.md) to install the required tools.

Verify the prerequisites:

```shell
$ java -version
$ docker info
$ docker compose version
$ task --version
$ ollama --version
```

## How to run?

```shell
# runs all tests
$ task test 

# formats java code using spotless
$ task format

# builds docker image
$ task build_image 

# starts app using docker compose
$ task start 
$ task stop
$ task restart
```

**NOTE:** For development, keep the watcher running in a separate terminal: `npm run css:watch`

* Application URL: http://localhost:8080
* Credentials: `admin@gmail.com/secret`, `siva@gmail.com/secret`

## Using mise
[mise](https://mise.jdx.dev/) can install the required SDKs (Java, Maven) and run tasks defined in `mise.toml`.

```shell
# Trust the project's mise.toml (one-time)
$ mise trust

# Install the SDKs (Java 25 Temurin, Maven)
$ mise install

# List available tasks
$ mise tasks

# Format code and run tests
$ mise run format
$ mise run test

# Run verification checks
$ mise run verify

# Build docker image
$ mise run build_image

# Run application in docker container
$ mise run start
$ mise run stop
$ mise run restart
```

## Deploying on k8s cluster

Set up a Kind cluster following [Installation Guide](docs/installation.md)

```shell
# create kind cluster 
$ task kind_create

# deploy app to kind cluster 
$ task k8s_deploy  // this will take a while to download ollama

# undeploy app
$ task k8s_undeploy

# destroy kind cluster 
$ task kind_destroy
```

Application URL: http://localhost:80

## AI Model Setup

FeedbackHub uses Spring AI and supports both Ollama and OpenAI as chat model providers. Ollama is the default provider.
The provider and model can be selected through environment variables when starting the application. 

To use Ollama:

```shell
$ AI_PROVIDER=ollama OLLAMA_MODEL=qwen3:8b ./mvnw spring-boot:run
```

To use OpenAI, provide an API key and optionally choose a model:

```shell
$ AI_PROVIDER=openai OPENAI_API_KEY=<your-api-key> OPENAI_MODEL=gpt-5 ./mvnw spring-boot:run
```

These environment variables map to the Spring AI settings in [`src/main/resources/application.properties`](src/main/resources/application.properties). 

`OLLAMA_URL` can also be set when Ollama is running somewhere other than `http://localhost:11434`.

To try a different Ollama model locally, pull it first and pass its name through `OLLAMA_MODEL`:

```shell
$ ollama pull <model-name>
$ AI_PROVIDER=ollama OLLAMA_MODEL=<model-name> ./mvnw spring-boot:run
```

Using an environment variable requires no source-file changes. To make another Ollama model the project default, update every place that declares or prepares the default model:

* [`src/main/resources/application.properties`](src/main/resources/application.properties) for the application default.
* [`docker/compose.yml`](docker/compose.yml) and [`docker/ollama-entrypoint.sh`](docker/ollama-entrypoint.sh) for Docker Compose.
* [`k8s/manifests/config.yaml`](k8s/manifests/config.yaml) for Kubernetes.
* This README and [`docs/installation.md`](docs/installation.md) to keep the setup instructions current.

## Using SonarQube MCP

The repository includes SonarQube MCP configuration in [`.mcp.json`](.mcp.json) and [`.codex/config.toml`](.codex/config.toml) to run the MCP server with Docker.

1. Copy the example environment file from the project root:

   ```shell
   cp .env.example .env
   ```

2. Set the values in `.env`:
   * `SONARQUBE_TOKEN`: Your SonarQube Cloud access token.
   * `SONARQUBE_ORG`: Your SonarQube Cloud organization key.

3. Start your AI agent from the project root with Docker running and the SonarQube MCP server enabled. Ask questions or perform tasks related to SonarQube, for example:

   ```text
   Show the open SonarQube issues for this project.
   Check the project's quality gate status.
   Help me fix the SonarQube issues in the modified files.
   ```

## Using Agent Skills

This repository includes project-specific Agent Skills in [`.agents/skills`](.agents/skills). 

| Skill                  | Purpose                                                                       |
|------------------------|-------------------------------------------------------------------------------|
| `$prd-to-requirements` | Generate use-case requirements from the PRD.                    |
| `$create-spec`      | Create a usecase spec from UseCaseID or user input. |
| `$imp-spec`   | Implement and test one `UC-###`, updating its status during the workflow.     |
| `$java-code-review`    | Review Java changes and create an actionable `review.md` report.              |

You may want to install additional skills from [sivalabs-agent-skills](https://github.com/sivaprasadreddy/sivalabs-agent-skills).
