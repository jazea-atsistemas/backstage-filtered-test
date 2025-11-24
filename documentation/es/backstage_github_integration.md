# Backstage + GitHub Integration (Technical Guide)

## 1. GitHub Authentication (OAuth App)

### 1.1 Create OAuth App

-   Navigate: **GitHub → Settings → Developer settings → OAuth Apps →
    New OAuth App**.
-   Configure:
    -   Application name: `Backstage`
    -   Homepage URL: `http://localhost:3000`
    -   Callback URL:
        `http://localhost:7007/api/auth/github/handler/frame`
-   Save `Client ID` and `Client Secret`.

### 1.2 Required Scopes

-   `read:user`
-   `user:email`
-   Optional: `read:org`

------------------------------------------------------------------------

## 2. Backstage Authentication Configuration

Edit `app-config.yaml`:

``` yaml
auth:
  environment: production
  providers:
    github:
      production:
        clientId: ${GITHUB_CLIENT_ID}
        clientSecret: ${GITHUB_CLIENT_SECRET}
        signIn:
          resolvers:
            - resolver: usernameMatchingUserEntityName
```

------------------------------------------------------------------------

## 3. Backend GitHub Integration

``` yaml
integrations:
  github:
    - host: github.com
      token: ${GITHUB_TOKEN}
```

GitHub Enterprise example:

``` yaml
integrations:
  github:
    - host: github.company.com
      apiBaseUrl: https://github.company.com/api/v3
      rawBaseUrl: https://github.company.com/raw
      token: ${GITHUB_TOKEN}
```

------------------------------------------------------------------------

## 4. Catalog Integration

### 4.1 `catalog-info.yaml` Example

``` yaml
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: service-name
  description: Service component
spec:
  type: service
  lifecycle: production
  owner: team-a
```

------------------------------------------------------------------------

## 4.2 Manual Registration

``` yaml
catalog:
  locations:
    - type: url
      target: https://github.com/org/repo/blob/main/catalog-info.yaml
      rules:
        - allow: [Component, API, System, Template]
```

------------------------------------------------------------------------

## 4.3 GitHub Discovery Provider

### Install module

    yarn --cwd packages/backend add @backstage/plugin-catalog-backend-module-github

### Register provider in backend

``` ts
import { GithubEntityProvider } from '@backstage/plugin-catalog-backend-module-github';

GithubEntityProvider.fromConfig(config, {
  logger,
  scheduler,
});
```

### Configure provider

``` yaml
catalog:
  providers:
    github:
      default:
        organization: my-org
        catalogPath: /catalog-info.yaml
        filters:
          branch: main
          repository: ".*"
        schedule:
          frequency: { minutes: 20 }
          timeout: { minutes: 3 }
```

------------------------------------------------------------------------

## 5. GitHub Org Import (Users + Groups)

``` yaml
catalog:
  providers:
    githubOrg:
      default:
        id: my-org
        orgUrl: https://github.com/my-org
        schedule:
          frequency: { minutes: 30 }
          timeout: { minutes: 5 }
```

------------------------------------------------------------------------

## 6. Scaffolder Integration

Scopes required:

-   `repo`
-   `workflow`
-   `admin:repo_hook`

Templates can use:

``` yaml
steps:
  - id: publish
    action: publish:github
```

------------------------------------------------------------------------

## 7. Deployment Checklist

-   [ ] OAuth App created\
-   [ ] `auth.providers.github` configured\
-   [ ] Backend integration active\
-   [ ] `catalog-info.yaml` placed in repos\
-   [ ] GitHub Discovery Provider enabled\
-   [ ] Optional: GitHub Org import\
-   [ ] Optional: Scaffolder GitHub automation enabled
