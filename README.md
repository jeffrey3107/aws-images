# Container images

How container images are built. Projects keep their own code and borrow the recipe from here, so a base image or security change is made once.

| Repository | What it holds |
|---|---|
| [aws-terraform-public](https://github.com/jeffrey3107/aws-terraform-public) | Infrastructure for every project |
| **aws-images** (this one) | How container images are built |
| [agent-control-demo](https://github.com/jeffrey3107/agent-control-demo) | The chatbot, its kill switch, tests and documents |
| [powerops-dcim](https://github.com/jeffrey3107/powerops-dcim) | The data center app, its tests and documents |

## Python apps

[python-app](python-app) builds any app that uses uv and keeps its code in an `app` package. The image:

- pins the exact Python base image
- installs only the versions in the project's lock file, without test tools
- does not run as root
- takes in only `pyproject.toml`, `uv.lock` and `app`, so a local `.env` cannot end up inside

Use it in a project's workflow, pinned to an exact commit of this repository:

```yaml
- uses: jeffrey3107/aws-images/python-app@COMMIT
  with:
    tag: my-app:${{ github.sha }}
```

## PowerOps DCIM

[powerops-dcim](powerops-dcim) builds the API, worker and web app of [PowerOps DCIM](https://github.com/jeffrey3107/powerops-dcim). It has its own recipe because it is a .NET and React app with three images.

## Changing a recipe

A change here reaches a project only when that project updates its pinned commit. The project's own checks then build the image, start it, and confirm it answers.

## Limits

- Images are built and tested on GitHub, then discarded. Nothing is stored in AWS yet. That needs an image registry and AWS access for the project, added in the infrastructure repository.
- This repository has no access to AWS and holds no secrets.
- The PowerOps base images are pinned to a version tag, not a digest.
