"""Shows failed tests on the summary page of a GitHub run.

Usage: python tool/report_failed_tests.py RESULTS, with the JSON that
`flutter test --file-reporter json:RESULTS` writes.
"""

import json
import sys

names, reasons = {}, {}
with open(sys.argv[1], encoding='utf8') as results:
    for line in results:
        event = json.loads(line)
        if not isinstance(event, dict):
            continue
        kind = event.get('type')
        if kind == 'testStart':
            names[event['test']['id']] = event['test']['name']
        elif kind == 'print':
            # Widget tests print the reason instead of reporting it.
            if 'EXCEPTION CAUGHT' in event['message']:
                reasons.setdefault(event['testID'], []).append(event['message'])
        elif kind == 'error':
            reasons.setdefault(event['testID'], []).append(event['error'])
        elif kind == 'testDone' and event['result'] != 'success':
            test = event['testID']
            text = f'{names[test]}\n' + '\n'.join(reasons.get(test, []))
            text = text[:3000].replace('%', '%25').replace('\n', '%0A')
            print(f'::error title=Test failed::{text}')
