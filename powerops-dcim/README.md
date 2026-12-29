# PowerOps DCIM images

Dockerfiles for [the application](https://github.com/jeffrey3107/powerops-dcim). `./build.sh` builds all three from a `powerops-dcim` clone next to this repository, and tags them `local` and with the code commit. Set `POWEROPS_CODE` if the code is somewhere else. Nothing is pushed to a registry.

| Image | Size | From |
|---|---|---|
| `powerops-api` | 484 MB | `dotnet.Dockerfile`, target `api`. Also applies migrations |
| `powerops-worker` | 483 MB | `dotnet.Dockerfile`, target `worker` |
| `powerops-web` | 91 MB | `web.Dockerfile`. nginx serves the app and forwards `/api` and `/hubs` |

They run as ordinary users, not root, and contain no passwords. [The Compose file](https://github.com/jeffrey3107/aws-terraform-public/tree/main/powerops-dcim) starts them with a read-only file system.

**For a local demo only.** The API has demo sign-in and refuses to start outside Development. Base images are pinned to a version tag, not a digest.
