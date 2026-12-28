#!/usr/bin/env python3
"""Fail if infrastructure image versions drift between Compose and Helm.

Checks (deployment/kubernetes-basic-setup/ is legacy and intentionally
excluded; it will be removed once the Helm charts are proven):

- PostgreSQL and Keycloak image tags are identical in docker-compose.yml,
  docker-compose.yml.example, the Helm values.yaml and the Chart.yaml
  appVersion, and are mentioned with that tag in deployment/k8s/README.md.
- Tags are pinned (no floating tag such as "latest" or "26").
- The deprecated Keycloak admin variables KEYCLOAK_ADMIN /
  KEYCLOAK_ADMIN_PASSWORD are not used in Compose or the Helm deployment;
  KC_BOOTSTRAP_ADMIN_USERNAME / KC_BOOTSTRAP_ADMIN_PASSWORD are set instead.

The realm ConfigMap sync is checked separately by
infrastructure/keycloak/sync-realm-configmap.py --check.

Usage: python3 deployment/k8s/check-deployment-versions.py
Python 3 standard library only. Paths resolve relative to this script.
"""

import re
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent  # deployment/k8s
REPO_ROOT = SCRIPT_DIR.parents[1]  # k8s -> deployment -> root

COMPOSE_FILES = ["docker-compose.yml", "docker-compose.yml.example"]
KEYCLOAK_DEPLOYMENT = "deployment/k8s/infrastructure/keycloak/templates/deployment.yaml"
README = "deployment/k8s/README.md"

# name -> (compose image regex, helm chart dir, readme image prefix, pinned-tag regex)
COMPONENTS = {
    "PostgreSQL": (
        r"image:\s*postgres:([^\s\"']+)",
        "deployment/k8s/infrastructure/postgres",
        "postgres:",
        r"^\d+(-[a-z]+)?$",
    ),
    "Keycloak": (
        r"image:\s*quay\.io/keycloak/keycloak:([^\s\"']+)",
        "deployment/k8s/infrastructure/keycloak",
        "quay.io/keycloak/keycloak:",
        r"^\d+\.\d+\.\d+$",
    ),
}


def read(rel_path, errors):
    path = REPO_ROOT / rel_path
    if not path.exists():
        errors.append(f"missing file: {rel_path}")
        return ""
    return path.read_text(encoding="utf-8")


def search(pattern, text, description, errors):
    match = re.search(pattern, text, re.MULTILINE)
    if not match:
        errors.append(f"could not find {description}")
        return None
    return match.group(1).strip("\"'")


def main():
    errors = []
    readme = read(README, errors)

    for name, (compose_re, chart_dir, readme_prefix, pinned_re) in COMPONENTS.items():
        tags = {}
        for compose_file in COMPOSE_FILES:
            tags[compose_file] = search(
                compose_re, read(compose_file, errors),
                f"{name} image tag in {compose_file}", errors,
            )
        values = read(f"{chart_dir}/values.yaml", errors)
        tags[f"{chart_dir}/values.yaml"] = search(
            r"^\s*tag:\s*\"?([^\"\s]+)\"?\s*$", values,
            f"{name} image.tag in {chart_dir}/values.yaml", errors,
        )
        chart = read(f"{chart_dir}/Chart.yaml", errors)
        tags[f"{chart_dir}/Chart.yaml (appVersion)"] = search(
            r"^appVersion:\s*\"?([^\"\s]+)\"?\s*$", chart,
            f"{name} appVersion in {chart_dir}/Chart.yaml", errors,
        )

        found = {tag for tag in tags.values() if tag}
        if len(found) > 1:
            detail = ", ".join(f"{path}={tag}" for path, tag in tags.items())
            errors.append(f"{name} version drift: {detail}")
            continue
        if not found:
            continue
        tag = found.pop()
        if not re.match(pinned_re, tag):
            errors.append(f"{name} tag '{tag}' is not a pinned version tag")
        if f"{readme_prefix}{tag}" not in readme:
            errors.append(f"{README} does not document {readme_prefix}{tag}")
        print(f"{name}: {readme_prefix}{tag} (Compose, Helm values, Chart appVersion, README)")

    for rel_path in COMPOSE_FILES + [KEYCLOAK_DEPLOYMENT]:
        text = read(rel_path, errors)
        if "KEYCLOAK_ADMIN" in text:
            errors.append(
                f"{rel_path} still uses deprecated KEYCLOAK_ADMIN* variables; "
                "use KC_BOOTSTRAP_ADMIN_USERNAME / KC_BOOTSTRAP_ADMIN_PASSWORD"
            )
        for variable in ("KC_BOOTSTRAP_ADMIN_USERNAME", "KC_BOOTSTRAP_ADMIN_PASSWORD"):
            if variable not in text:
                errors.append(f"{rel_path} does not set {variable}")

    if errors:
        print("\nDeployment version check FAILED:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        sys.exit(1)
    print("OK: no deployment version drift (kubernetes-basic-setup excluded).")


if __name__ == "__main__":
    main()
