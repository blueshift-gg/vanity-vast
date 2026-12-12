# vanity-vast

Docker image with Rust and [cavemanloverboy/vanity](https://github.com/cavemanloverboy/vanity) (CUDA build), for grinding Solana vanity addresses on Vast.ai.

**Image:** `ghcr.io/blueshift-gg/vanity:latest` (also tagged with the vanity version, e.g. `:0.10.1`)

Built for compute capabilities 75, 80, 86, 89, 90, 120 (Turing through Blackwell / RTX 5090). Requires a host driver supporting CUDA ≥ 12.8.

## Vast.ai website

Create a template with:

- **Image:** `ghcr.io/blueshift-gg/vanity:latest`
- **Launch mode:** SSH
- **Disk:** 15 GB
- **On-start script:**

```bash
tmux new -d -s grind 'vanity grind --base <WALLET> --owner <OWNER> --pattern Foo... --pattern ...Bar --num-gpus $(nvidia-smi -L | wc -l) 2>&1 | tee /root/vanity.log'
```

Filter offers by CUDA ≥ 12.8. Results land in `/root/vanity.log`.

## Vast.ai CLI

```bash
IMAGE=ghcr.io/blueshift-gg/vanity:latest ./launch.sh <OFFER_ID> <WALLET> <OWNER> Foo... ...Bar Baz...Qux
```

## Updating vanity

Bump `ARG VANITY_VERSION` in the `Dockerfile` and push to `main`.
