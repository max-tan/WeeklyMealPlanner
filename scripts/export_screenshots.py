#!/usr/bin/env python3
"""Export screenshot attachments from an .xcresult bundle produced by `xcodebuild test`.

`xcresulttool get` without --id only returns the shallow top-level summary;
the actual per-test attachments are reached by following nested Reference
objects (testsRef -> summaries -> test -> summaryRef -> activitySummaries ->
attachments). This walks the tree and resolves every Reference it finds, then
collects any ActionTestAttachment nodes (the screenshots attached via
XCTAttachment in the UI test) and exports each one as a PNG.

Safe to run even if the result bundle is missing or has no attachments.

Usage: export_screenshots.py [result_bundle] [output_dir]
Defaults to TestResults.xcresult -> UITestScreenshots when no args are given.
"""
import json
import os
import subprocess
import sys


def xcresulttool_get(result_bundle, ref_id=None):
    args = ["xcrun", "xcresulttool", "get", "--legacy", "--path", result_bundle, "--format", "json"]
    if ref_id:
        args += ["--id", ref_id]
    out = subprocess.check_output(args)
    return json.loads(out)


def collect(result_bundle, node, attachments, visited):
    if isinstance(node, dict):
        type_name = node.get("_type", {}).get("_name")

        if type_name == "ActionTestAttachment":
            name = node.get("name", {}).get("_value", "screenshot")
            payload_id = node.get("payloadRef", {}).get("id", {}).get("_value")
            if payload_id:
                attachments.append((name, payload_id))

        if type_name == "Reference":
            ref_id = node.get("id", {}).get("_value")
            if ref_id and ref_id not in visited:
                visited.add(ref_id)
                try:
                    referenced = xcresulttool_get(result_bundle, ref_id)
                    collect(result_bundle, referenced, attachments, visited)
                except subprocess.CalledProcessError as exc:
                    print(f"Warning: could not resolve reference {ref_id}: {exc}", file=sys.stderr)

        for key, value in node.items():
            if key != "_type":
                collect(result_bundle, value, attachments, visited)
    elif isinstance(node, list):
        for item in node:
            collect(result_bundle, item, attachments, visited)


def main():
    result_bundle = sys.argv[1] if len(sys.argv) > 1 else "TestResults.xcresult"
    output_dir = sys.argv[2] if len(sys.argv) > 2 else "UITestScreenshots"

    if not os.path.isdir(result_bundle):
        print(f"No result bundle at {result_bundle}; nothing to export.")
        return

    root = xcresulttool_get(result_bundle)
    attachments = []
    collect(result_bundle, root, attachments, visited=set())

    if not attachments:
        print("No screenshot attachments found in test results.")
        return

    os.makedirs(output_dir, exist_ok=True)
    seen = {}
    for name, payload_id in attachments:
        seen[name] = seen.get(name, 0) + 1
        suffix = f"-{seen[name]}" if seen[name] > 1 else ""
        safe_name = "".join(c for c in name if c.isalnum() or c in "-_.") or "screenshot"
        dest = os.path.join(output_dir, f"{safe_name}{suffix}.png")
        subprocess.check_call([
            "xcrun", "xcresulttool", "export", "--legacy",
            "--path", result_bundle,
            "--id", payload_id,
            "--output-path", dest,
            "--type", "file",
        ])
        print(f"Exported {dest}")


if __name__ == "__main__":
    sys.exit(main())
