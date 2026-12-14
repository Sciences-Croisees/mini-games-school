import json
import os
import sys

SEVERITY_TO_COMMAND = {"error": "error", "warning": "warning"}


def escape_data(text):
    return text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def escape_property(text):
    return escape_data(text).replace(":", "%3A").replace(",", "%2C")


def main(report_path):
    with open(report_path, encoding="utf-8") as report:
        content = report.read().strip()
    diagnostics = json.loads(content) if content else []

    counts = {"error": 0, "warning": 0}
    rows = []
    for diagnostic in diagnostics:
        severity = SEVERITY_TO_COMMAND.get(diagnostic["severity"], "notice")
        counts[severity] = counts.get(severity, 0) + 1
        span = diagnostic.get("span") or {}
        line = span.get("line", 1)
        column = span.get("column", 1)
        print(
            f"::{severity} file={escape_property(diagnostic['file'])},line={line},col={column},"
            f"title={escape_property(diagnostic['rule'])}::{escape_data(diagnostic['message'])}"
        )
        rows.append(
            f"| {severity} | `{diagnostic['file']}:{line}` | `{diagnostic['rule']}` "
            f"| {diagnostic['message']} |"
        )

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a", encoding="utf-8") as summary:
            summary.write(
                f"## gdstyle : {counts['error']} erreur(s), {counts['warning']} warning(s)\n\n"
            )
            if rows:
                summary.write("| Severite | Emplacement | Regle | Message |\n|---|---|---|---|\n")
                summary.write("\n".join(rows) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
