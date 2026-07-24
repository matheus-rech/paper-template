#!/usr/bin/env python3
"""Validate every paper config before spending time on a render.

    python3 scripts/validate_configs.py [configs/my_paper.yml ...]

Checks structural keys and the module -> settings-block contract enforced by
paper_template.qmd. Exits non-zero on error; warnings do not fail the build.
"""
from __future__ import annotations

import glob
import sys

try:
    import yaml
except ImportError:  # pragma: no cover
    sys.exit("pyyaml is required: pip install pyyaml")

REQUIRED = {
    "paper": ["title", "target_journal"],
    "sample": ["data_file", "age_min", "include_waves", "survey_weight"],
    "outcomes": ["primary"],
    "exposures": ["primary"],
}

KNOWN_MODULES = [
    "table1", "prevalence_map", "poisson_PR", "iptw", "lca", "network",
    "decomposition", "evalue", "ml_clustering", "iptw_diagnostics", "mediation",
]

# module -> (settings block, required keys inside it)
MODULE_SETTINGS = {
    "iptw": ("iptw_settings", ["treatment", "ps_covariates"]),
    "lca": ("lca_settings", ["indicators", "classes_to_try", "primary_classes"]),
    "ml_clustering": ("lca_settings", ["indicators", "primary_classes"]),
    "network": ("network_settings", ["variables"]),
    "decomposition": ("decomposition_settings", ["group_var", "covariates"]),
}


def validate(path: str) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []
    with open(path) as fh:
        cfg = yaml.safe_load(fh) or {}

    for section, keys in REQUIRED.items():
        if section not in cfg or not isinstance(cfg[section], dict):
            errors.append(f"missing section: {section}:")
            continue
        for key in keys:
            if cfg[section].get(key) in (None, ""):
                errors.append(f"missing key: {section}.{key}")

    modules = cfg.get("modules") or {}
    if not modules:
        errors.append("missing section: modules:")
    for name in modules:
        if name not in KNOWN_MODULES:
            warnings.append(f"unknown module toggle ignored by the template: modules.{name}")

    for module, (block, keys) in MODULE_SETTINGS.items():
        if modules.get(module) is not True:
            continue
        settings = cfg.get(block)
        if not isinstance(settings, dict):
            errors.append(f"modules.{module} is true but {block}: is missing")
            continue
        for key in keys:
            if settings.get(key) in (None, "", []):
                errors.append(f"modules.{module} is true but {block}.{key} is empty")

    if modules.get("iptw_diagnostics") is True and modules.get("iptw") is not True:
        warnings.append("modules.iptw_diagnostics has no effect while modules.iptw is false")
    if modules.get("evalue") is True and modules.get("poisson_PR") is not True:
        warnings.append("modules.evalue needs modules.poisson_PR to produce a model table")

    lca = cfg.get("lca_settings") or {}
    if lca:
        tried, primary = lca.get("classes_to_try") or [], lca.get("primary_classes")
        if tried and primary and primary not in tried:
            errors.append(
                f"lca_settings.primary_classes ({primary}) is not in classes_to_try {tried}")

    return errors, warnings


def main() -> int:
    paths = sys.argv[1:] or sorted(
        p for p in glob.glob("configs/*.yml") if not p.endswith("_template.yml"))
    if not paths:
        print("no configs found under configs/")
        return 1

    failed = 0
    for path in paths:
        errors, warnings = validate(path)
        status = "FAIL" if errors else "ok"
        print(f"[{status}] {path}")
        for message in errors:
            print(f"    error:   {message}")
        for message in warnings:
            print(f"    warning: {message}")
        failed += bool(errors)

    print(f"\n{len(paths)} config(s) checked, {failed} with errors")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
