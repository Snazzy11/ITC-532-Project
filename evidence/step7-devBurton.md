### 1
$ helm list -n monitoring
NAME      	NAMESPACE 	REVISION	UPDATED                               	STATUS  	CHART                       	APP VERSION
monitoring	monitoring	1       	2026-12-13 13:40:58.16479302 -0500 EST	deployed	kube-prometheus-stack-92.3.0	v0.94.1    

[exit 0]

### 1
$ kubectl -n monitoring get pods
NAME                                                   READY   STATUS    RESTARTS   AGE
monitoring-kube-prometheus-operator-7596b96ffd-j7zzq   1/1     Running   0          57s
monitoring-kube-state-metrics-c6f854747-zb889          1/1     Running   0          57s
monitoring-prometheus-node-exporter-94v8h              1/1     Running   0          57s
prometheus-monitoring-kube-prometheus-prometheus-0     2/2     Running   0          48s

[exit 0]

### 1
$ curl -s http://localhost:9090/api/v1/query --data-urlencode query=sum\ by\ \(pod\)\ \(rate\(container_cpu_usage_seconds_total\{namespace=\"project-dev\"\}\[5m\]\)\)
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"pod":"directory-6645767fc6-nr2wz"},"value":[1797187331.674,"0.000789197079919251"]},{"metric":{"pod":"db-0"},"value":[1797187331.674,"0.0008453119023995908"]},{"metric":{"pod":"membership-55c56c5fdb-b4m75"},"value":[1797187331.674,"0.0009766050428664608"]},{"metric":{"pod":"membership-55c56c5fdb-mfxmx"},"value":[1797187331.674,"0.0007932002939096001"]},{"metric":{"pod":"api-655cd89f69-tbqpz"},"value":[1797187331.674,"0.0008176112213870147"]},{"metric":{"pod":"membership-55c56c5fdb-l6gbk"},"value":[1797187331.674,"0.001067952361163869"]},{"metric":{"pod":"membership-55c56c5fdb-q9w2w"},"value":[1797187331.674,"0.0009347398861538466"]}]}}
[exit 0]

### 1
$ curl -s http://localhost:9090/api/v1/query --data-urlencode query=kube_deployment_status_replicas_available\{namespace=\"project-dev\"\}
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"__name__":"kube_deployment_status_replicas_available","container":"kube-state-metrics","deployment":"api","endpoint":"http","instance":"10.42.0.197:8080","job":"kube-state-metrics","namespace":"project-dev","pod":"monitoring-kube-state-metrics-c6f854747-zb889","service":"monitoring-kube-state-metrics"},"value":[1797187331.703,"1"]},{"metric":{"__name__":"kube_deployment_status_replicas_available","container":"kube-state-metrics","deployment":"membership","endpoint":"http","instance":"10.42.0.197:8080","job":"kube-state-metrics","namespace":"project-dev","pod":"monitoring-kube-state-metrics-c6f854747-zb889","service":"monitoring-kube-state-metrics"},"value":[1797187331.703,"6"]},{"metric":{"__name__":"kube_deployment_status_replicas_available","container":"kube-state-metrics","deployment":"firstservice","endpoint":"http","instance":"10.42.0.197:8080","job":"kube-state-metrics","namespace":"project-dev","pod":"monitoring-kube-state-metrics-c6f854747-zb889","service":"monitoring-kube-state-metrics"},"value":[1797187331.703,"1"]},{"metric":{"__name__":"kube_deployment_status_replicas_available","container":"kube-state-metrics","deployment":"directory","endpoint":"http","instance":"10.42.0.197:8080","job":"kube-state-metrics","namespace":"project-dev","pod":"monitoring-kube-state-metrics-c6f854747-zb889","service":"monitoring-kube-state-metrics"},"value":[1797187331.703,"1"]},{"metric":{"__name__":"kube_deployment_status_replicas_available","container":"kube-state-metrics","deployment":"cache","endpoint":"http","instance":"10.42.0.197:8080","job":"kube-state-metrics","namespace":"project-dev","pod":"monitoring-kube-state-metrics-c6f854747-zb889","service":"monitoring-kube-state-metrics"},"value":[1797187331.703,"1"]}]}}
[exit 0]

### 1
$ kubectl -n monitoring get prometheusrule itc532-project-rules -o yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  annotations:
    kubectl.kubernetes.io/last-applied-configuration: |
      {"apiVersion":"monitoring.coreos.com/v1","kind":"PrometheusRule","metadata":{"annotations":{},"labels":{"release":"monitoring"},"name":"itc532-project-rules","namespace":"monitoring"},"spec":{"groups":[{"name":"itc532.api","rules":[{"alert":"ApiUnavailable","annotations":{"description":"Deployment project-dev/api reports {{ $value }} available replicas, below the minimum of 1. The API is down.","runbook":"First run: kubectl -n project-dev describe deployment/api, then check its events for scaling, scheduling or image-pull failures.","summary":"api in project-dev has no available replicas"},"expr":"kube_deployment_status_replicas_available{namespace=\"project-dev\", deployment=\"api\"} \u003c 1","for":"1m","labels":{"severity":"critical","team":"itc532"}}]},{"name":"itc532.membership","rules":[{"alert":"MembershipUnavailable","annotations":{"description":"The membership deployment has {{ $value }} available replicas. New club membership requests cannot be served.","runbook":"First run kubectl -n project-dev describe deployment/membership and check the replica count and recent events.","summary":"No membership replicas are available in project-dev"},"expr":"kube_deployment_status_replicas_available{namespace=\"project-dev\", deployment=\"membership\"} \u003c 1","for":"1m","labels":{"severity":"critical","team":"itc532"}}]}]}}
    prometheus-operator-validated: "true"
  creationTimestamp: "2026-12-13T18:41:54Z"
  generation: 1
  labels:
    release: monitoring
  name: itc532-project-rules
  namespace: monitoring
  resourceVersion: "117756"
  uid: 0d5db57a-bf71-486c-865a-383c65bdc23e
spec:
  groups:
  - name: itc532.api
    rules:
    - alert: ApiUnavailable
      annotations:
        description: Deployment project-dev/api reports {{ $value }} available replicas,
          below the minimum of 1. The API is down.
        runbook: 'First run: kubectl -n project-dev describe deployment/api, then
          check its events for scaling, scheduling or image-pull failures.'
        summary: api in project-dev has no available replicas
      expr: kube_deployment_status_replicas_available{namespace="project-dev", deployment="api"}
        < 1
      for: 1m
      labels:
        severity: critical
        team: itc532
  - name: itc532.membership
    rules:
    - alert: MembershipUnavailable
      annotations:
        description: The membership deployment has {{ $value }} available replicas.
          New club membership requests cannot be served.
        runbook: First run kubectl -n project-dev describe deployment/membership and
          check the replica count and recent events.
        summary: No membership replicas are available in project-dev
      expr: kube_deployment_status_replicas_available{namespace="project-dev", deployment="membership"}
        < 1
      for: 1m
      labels:
        severity: critical
        team: itc532

[exit 0]

### 1
$ kubectl -n project-dev get hpa membership
NAME         REFERENCE               TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
membership   Deployment/membership   cpu: 36%/50%   1         6         6          7d15h

[exit 0]

### 1
$ kubectl -n project-dev scale deployment/membership --replicas=0
deployment.apps/membership scaled

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"KubePodNotReady"
"state":"pending"
{"labels":{"alertname":"KubeStatefulSetReplicasMismatch"
"state":"pending"
{"labels":{"alertname":"KubeHpaReplicasMismatch"
"state":"pending"
{"labels":{"alertname":"KubeHpaMaxedOut"
"state":"pending"
{"labels":{"alertname":"Watchdog"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"MembershipUnavailable"
"state":"pending"
{"labels":{"alertname":"KubePodNotReady"
"state":"pending"
{"labels":{"alertname":"KubeStatefulSetReplicasMismatch"
"state":"pending"
{"labels":{"alertname":"KubeHpaReplicasMismatch"
"state":"pending"
{"labels":{"alertname":"KubeHpaMaxedOut"
"state":"pending"
{"labels":{"alertname":"Watchdog"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"KubeHpaMaxedOut"
"state":"pending"
{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"pending"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"pending"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"
{"labels":{"alertname":"Watchdog"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"
{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"
{"labels":{"alertname":"Watchdog"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"

[exit 0]

### 1
$ kubectl -n project-dev scale deployment/membership --replicas=1
deployment.apps/membership scaled

[exit 0]

### 1
$ kubectl -n project-dev get deploy membership
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
membership   1/1     1            1           7d15h

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"
{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"

[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"MembershipUnavailable"
"state":"firing"
{"labels":{"alertname":"KubePodNotReady"
"state":"pending"
{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"

[exit 0]

### 1
$ curl -s http://localhost:9090/api/v1/query --data-urlencode query=kube_deployment_status_replicas_available\{namespace=\"project-dev\"\,deployment=\"membership\"\}\ \>=\ 1
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"__name__":"kube_deployment_status_replicas_available","container":"kube-state-metrics","deployment":"membership","endpoint":"http","instance":"10.42.0.197:8080","job":"kube-state-metrics","namespace":"project-dev","pod":"monitoring-kube-state-metrics-c6f854747-zb889","service":"monitoring-kube-state-metrics"},"value":[1797187618.608,"1"]}]}}
[exit 0]

### 1
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"

[exit 0]

### 1
$ sh -c curl\ -fsS\ localhost:9090/api/v1/rules\ \|\ jq\ -c\ \'.data.groups\[\].rules\[\]\|select\(.name==\"MembershipUnavailable\"\)\|\{name\,health\,state\}\'
{"name":"MembershipUnavailable","health":"ok","state":"inactive"}

[exit 0]

### 2
$ kubectl -n project-dev get deployment membership -o custom-columns=NAME:.metadata.name\,IMAGE:.spec.template.spec.containers\[0\].image
NAME         IMAGE
membership   project/membership:dev

[exit 0]

### 2
$ docker run --rm -v trivy-cache:/root/.cache/trivy -v /home/devburton/itc532/scan:/scan aquasec/trivy:0.75.0 image --no-progress --skip-version-check --input /scan/image.tar --severity HIGH\,CRITICAL
2026-12-13T18:37:28Z	INFO	[vulndb] Need to update DB
2026-12-13T18:37:28Z	INFO	[vulndb] Downloading vulnerability DB...
2026-12-13T18:37:28Z	INFO	[vulndb] Downloading artifact...	repo="mirror.gcr.io/aquasec/trivy-db:2"
2026-12-13T18:37:53Z	INFO	[vulndb] Artifact successfully downloaded	repo="mirror.gcr.io/aquasec/trivy-db:2"
2026-12-13T18:37:53Z	INFO	[vuln] Vulnerability scanning is enabled
2026-12-13T18:37:53Z	INFO	[secret] Secret scanning is enabled
2026-12-13T18:37:53Z	INFO	[secret] If your scanning is slow, please try '--scanners vuln' to disable secret scanning
2026-12-13T18:37:53Z	INFO	[secret] Please see https://trivy.dev/docs/v0.75/guide/scanner/secret#recommendation for faster secret detection
2026-12-13T18:37:55Z	WARN	Third-party SBOM may lead to inaccurate vulnerability detection
2026-12-13T18:37:55Z	WARN	Recommend using Trivy to generate SBOMs
2026-12-13T18:37:55Z	WARN	Third-party SBOM may lead to inaccurate vulnerability detection
2026-12-13T18:37:55Z	WARN	Recommend using Trivy to generate SBOMs
2026-12-13T18:37:56Z	INFO	[python] Licenses acquired from one or more METADATA files may be subject to additional terms. Use `--debug` flag to see all affected packages.
2026-12-13T18:37:56Z	INFO	Detected OS	family="debian" version="13.7"
2026-12-13T18:37:56Z	INFO	[debian] Detecting vulnerabilities...	os_version="13" pkg_num=87
2026-12-13T18:37:56Z	INFO	Number of language-specific files	num=1
2026-12-13T18:37:56Z	INFO	[python-pkg] Detecting vulnerabilities...
2026-12-13T18:37:56Z	WARN	Using severities from other vendors for some vulnerabilities. Read https://trivy.dev/docs/v0.75/guide/scanner/vulnerability#severity-selection for details.

Report Summary

┌──────────────────────────────────────────────────────────────────────────────────┬────────────┬─────────────────┬─────────┐
│                                      Target                                      │    Type    │ Vulnerabilities │ Secrets │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ /scan/image.tar (debian 13.7)                                                    │   debian   │       59        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ Python                                                                           │ python-pkg │        6        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/annotated_doc-0.0.6.dist-info/METADATA     │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/annotated_types-0.8.0.dist-info/METADATA   │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/anyio-4.16.0.dist-info/METADATA            │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/click-8.5.1.dist-info/METADATA             │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/fastapi-0.143.0.dist-info/METADATA         │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/h11-0.16.0.dist-info/METADATA              │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/httptools-0.9.0.dist-info/METADATA         │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/idna-3.20.dist-info/METADATA               │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/opentelemetry_api-1.45.2.dist-info/METADA- │ python-pkg │        0        │    -    │
│ TA                                                                               │            │                 │         │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/pip-26.2.1.dist-info/METADATA              │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/pydantic-2.14.1.dist-info/METADATA         │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/pydantic_core-2.50.1.dist-info/METADATA    │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/python_dotenv-1.2.4.dist-info/METADATA     │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/pyyaml-6.0.3.dist-info/METADATA            │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/starlette-1.10.0.dist-info/METADATA        │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/typing_extensions-4.16.0.dist-info/METADA- │ python-pkg │        0        │    -    │
│ TA                                                                               │            │                 │         │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/typing_inspection-0.4.5.dist-info/METADATA │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/uvicorn-0.54.0.dist-info/METADATA          │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/uvloop-0.23.0.dist-info/METADATA           │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/watchfiles-1.3.0.dist-info/METADATA        │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ opt/venv/lib/python3.14/site-packages/websockets-17.4.dist-info/METADATA         │ python-pkg │        0        │    -    │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────────────┼─────────┤
│ usr/local/lib/python3.14/site-packages/pip-26.2.1.dist-info/METADATA             │ python-pkg │        0        │    -    │
└──────────────────────────────────────────────────────────────────────────────────┴────────────┴─────────────────┴─────────┘
Legend:
- '-': Not scanned
- '0': Clean (no security findings detected)


/scan/image.tar (debian 13.7)
=============================
Total: 59 (HIGH: 59, CRITICAL: 0)

┌─────────────────────────┬─────────────────┬──────────┬──────────────┬───────────────────────────────────┬──────────────────────────────────┬──────────────────────────────────────────────────────────────┐
│         Library         │  Vulnerability  │ Severity │    Status    │         Installed Version         │          Fixed Version           │                            Title                             │
├─────────────────────────┼─────────────────┼──────────┼──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ apt                     │ CVE-2026-109518 │ HIGH     │ fixed        │ 3.0.3                             │ 3.0.4                            │ apt: apt: Remote code execution via hard link reuse during   │
│                         │                 │          │              │                                   │                                  │ package download...                                          │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-109518                  │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ bsdutils                │ CVE-2026-76642  │          │ affected     │ 1:2.41.5-0+deb13u1                │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libacl1                 │ CVE-2026-54369  │          │              │ 2.3.2-2+b1                        │                                  │ acl: Symlink traversal privilege escalation via libacl       │
│                         │                 │          │              │                                   │                                  │ functions                                                    │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-54369                   │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libapt-pkg7.0           │ CVE-2026-109518 │          │ fixed        │ 3.0.3                             │ 3.0.4                            │ apt: apt: Remote code execution via hard link reuse during   │
│                         │                 │          │              │                                   │                                  │ package download...                                          │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-109518                  │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libblkid1               │ CVE-2026-76642  │          │ affected     │ 2.41.5-0+deb13u1                  │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libc-bin                │ CVE-2026-136270 │          │ fixed        │ 2.41-12+deb13u4                   │ 2.41-12+deb13u6                  │ glibc: Privilege escalation in AT_SECURE programs using      │
│                         │                 │          │              │                                   │                                  │ OUTPUT_CHARSET environment variable                          │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-136270                  │
├─────────────────────────┤                 │          │              │                                   │                                  │                                                              │
│ libc6                   │                 │          │              │                                   │                                  │                                                              │
│                         │                 │          │              │                                   │                                  │                                                              │
│                         │                 │          │              │                                   │                                  │                                                              │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ liblastlog2-2           │ CVE-2026-76642  │          │ affected     │ 2.41.5-0+deb13u1                  │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libmount1               │ CVE-2026-76642  │          │              │                                   │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libncursesw6            │ CVE-2025-69720  │          │              │ 6.5+20250216-2                    │                                  │ ncurses: ncurses: Buffer overflow vulnerability may lead to  │
│                         │                 │          │              │                                   │                                  │ arbitrary code execution.                                    │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2025-69720                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libsmartcols1           │ CVE-2026-76642  │          │              │ 2.41.5-0+deb13u1                  │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libsqlite3-0            │ CVE-2026-119373 │          │              │ 3.46.1-7+deb13u2                  │                                  │ sqlite: sqlite: Denial of service via heap-based buffer      │
│                         │                 │          │              │                                   │                                  │ overflow in FTS5                                             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-119373                  │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-119374 │          │              │                                   │                                  │ sqlite: sqlite: Arbitrary code execution via corrupted FTS5  │
│                         │                 │          │              │                                   │                                  │ index                                                        │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-119374                  │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-119379 │          │              │                                   │                                  │ sqlite: sqlite: Arbitrary code execution via crafted session │
│                         │                 │          │              │                                   │                                  │ changesets                                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-119379                  │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libssl3t64              │ CVE-2026-107494 │          │ fixed        │ 3.5.7-1~deb13u3                   │ 3.5.10-1~deb13u1                 │ openssl: OpenSSL: Denial of Service via unbounded QUIC frame │
│                         │                 │          │              │                                   │                                  │ queueing                                                     │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-107494                  │
│                         ├─────────────────┤          │              │                                   │                                  ├──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-124709 │          │              │                                   │                                  │ openssl: openssl: Denial of Service via memory leak in QUIC  │
│                         │                 │          │              │                                   │                                  │ stream handling...                                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-124709                  │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libsystemd0             │ CVE-2026-16742  │          │ affected     │ 257.13-1~deb13u1                  │                                  │ systemd: systemd-homed: Local privilege escalation via       │
│                         │                 │          │              │                                   │                                  │ missing home-record signature verification                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-16742                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libtinfo6               │ CVE-2025-69720  │          │              │ 6.5+20250216-2                    │                                  │ ncurses: ncurses: Buffer overflow vulnerability may lead to  │
│                         │                 │          │              │                                   │                                  │ arbitrary code execution.                                    │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2025-69720                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libudev1                │ CVE-2026-16742  │          │              │ 257.13-1~deb13u1                  │                                  │ systemd: systemd-homed: Local privilege escalation via       │
│                         │                 │          │              │                                   │                                  │ missing home-record signature verification                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-16742                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libuuid1                │ CVE-2026-76642  │          │              │ 2.41.5-0+deb13u1                  │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ libzstd1                │ CVE-2026-124851 │          │ fixed        │ 1.5.7+dfsg-1                      │ 1.5.7+dfsg-1+deb13u1             │ zstd: Zstandard Information Disclosure via Uninitialized     │
│                         │                 │          │              │                                   │                                  │ Buffer                                                       │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-124851                  │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ login                   │ CVE-2026-76642  │          │ affected     │ 1:4.16.0-2+really2.41.5-0+deb13u1 │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ mount                   │ CVE-2026-76642  │          │              │ 2.41.5-0+deb13u1                  │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          │              ├───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ ncurses-base            │ CVE-2025-69720  │          │              │ 6.5+20250216-2                    │                                  │ ncurses: ncurses: Buffer overflow vulnerability may lead to  │
│                         │                 │          │              │                                   │                                  │ arbitrary code execution.                                    │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2025-69720                   │
├─────────────────────────┤                 │          │              │                                   ├──────────────────────────────────┤                                                              │
│ ncurses-bin             │                 │          │              │                                   │                                  │                                                              │
│                         │                 │          │              │                                   │                                  │                                                              │
│                         │                 │          │              │                                   │                                  │                                                              │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ openssl                 │ CVE-2026-107494 │          │ fixed        │ 3.5.7-1~deb13u3                   │ 3.5.10-1~deb13u1                 │ openssl: OpenSSL: Denial of Service via unbounded QUIC frame │
│                         │                 │          │              │                                   │                                  │ queueing                                                     │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-107494                  │
│                         ├─────────────────┤          │              │                                   │                                  ├──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-124709 │          │              │                                   │                                  │ openssl: openssl: Denial of Service via memory leak in QUIC  │
│                         │                 │          │              │                                   │                                  │ stream handling...                                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-124709                  │
├─────────────────────────┼─────────────────┤          │              │                                   │                                  ├──────────────────────────────────────────────────────────────┤
│ openssl-provider-legacy │ CVE-2026-107494 │          │              │                                   │                                  │ openssl: OpenSSL: Denial of Service via unbounded QUIC frame │
│                         │                 │          │              │                                   │                                  │ queueing                                                     │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-107494                  │
│                         ├─────────────────┤          │              │                                   │                                  ├──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-124709 │          │              │                                   │                                  │ openssl: openssl: Denial of Service via memory leak in QUIC  │
│                         │                 │          │              │                                   │                                  │ stream handling...                                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-124709                  │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ perl-base               │ CVE-2026-9538   │          │ fix_deferred │ 5.40.1-6+deb13u1                  │                                  │ perl-Archive-Tar: perl-Archive-Tar: Denial of Service via    │
│                         │                 │          │              │                                   │                                  │ crafted tar header with large entry...                       │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-9538                    │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ util-linux              │ CVE-2026-76642  │          │ affected     │ 2.41.5-0+deb13u1                  │                                  │ util-linux: util-linux: failed external mount helper still   │
│                         │                 │          │              │                                   │                                  │ runs privileged X-mount post-hooks                           │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-76642                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78408  │          │              │                                   │                                  │ util-linux: util-linux: nsenter --join-cgroup leaks root     │
│                         │                 │          │              │                                   │                                  │ cgroup migration authority                                   │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78408                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78409  │          │              │                                   │                                  │ util-linux: util-linux: X-mount.subdir detached-tree         │
│                         │                 │          │              │                                   │                                  │ resolution can escape via intermediate symlinks              │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78409                   │
│                         ├─────────────────┤          │              │                                   ├──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│                         │ CVE-2026-78410  │          │              │                                   │                                  │ util-linux: util-linux: restricted bind mounts do not pin    │
│                         │                 │          │              │                                   │                                  │ the source, allowing X-mount.owner/group/mode...             │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-78410                   │
├─────────────────────────┼─────────────────┤          ├──────────────┼───────────────────────────────────┼──────────────────────────────────┼──────────────────────────────────────────────────────────────┤
│ zlib1g                  │ CVE-2026-85091  │          │ fixed        │ 1:1.3.dfsg+really1.3.1-1+b1       │ 1:1.3.dfsg+really1.3.1-1+deb13u1 │ zlib: zlib: Heap buffer overflow in gz_vacate() allows       │
│                         │                 │          │              │                                   │                                  │ arbitrary code execution                                     │
│                         │                 │          │              │                                   │                                  │ https://avd.aquasec.com/nvd/cve-2026-85091                   │
└─────────────────────────┴─────────────────┴──────────┴──────────────┴───────────────────────────────────┴──────────────────────────────────┴──────────────────────────────────────────────────────────────┘

Python (python-pkg)
===================
Total: 6 (HIGH: 5, CRITICAL: 1)

┌────────────┬─────────────────────┬──────────┬────────┬───────────────────┬───────────────┬────────────────────────────────────────────────────────────┐
│  Library   │    Vulnerability    │ Severity │ Status │ Installed Version │ Fixed Version │                           Title                            │
├────────────┼─────────────────────┼──────────┼────────┼───────────────────┼───────────────┼────────────────────────────────────────────────────────────┤
│ certifi    │ CVE-2026-144304     │ CRITICAL │ fixed  │ 2026.6.17         │ 2026.10.18    │ python-certifi: Certifi: Distrust eMudhra intermediate CA  │
│            │                     │          │        │                   │               │ certificates due to security concerns                      │
│            │                     │          │        │                   │               │ https://avd.aquasec.com/nvd/cve-2026-144304                │
├────────────┼─────────────────────┼──────────┤        ├───────────────────┼───────────────┼────────────────────────────────────────────────────────────┤
│ msgpack    │ CVE-2026-114613     │ HIGH     │        │ 1.1.2             │ 1.2.3         │ msgpack: msgpack: Denial of Service via memory leak during │
│            │                     │          │        │                   │               │ map deserialization                                        │
│            │                     │          │        │                   │               │ https://avd.aquasec.com/nvd/cve-2026-114613                │
│            ├─────────────────────┤          │        │                   ├───────────────┼────────────────────────────────────────────────────────────┤
│            │ GHSA-6v7p-g79w-8964 │          │        │                   │ 1.2.1         │ MessagePack for Python: Out-of-bounds read / crash on      │
│            │                     │          │        │                   │               │ Unpacker reuse after a...                                  │
│            │                     │          │        │                   │               │ https://github.com/advisories/GHSA-6v7p-g79w-8964          │
├────────────┼─────────────────────┤          │        ├───────────────────┼───────────────┼────────────────────────────────────────────────────────────┤
│ setuptools │ CVE-2025-47273      │          │        │ 70.3.0            │ 78.1.1        │ setuptools: Path Traversal Vulnerability in setuptools     │
│            │                     │          │        │                   │               │ PackageIndex                                               │
│            │                     │          │        │                   │               │ https://avd.aquasec.com/nvd/cve-2025-47273                 │
├────────────┼─────────────────────┤          │        ├───────────────────┼───────────────┼────────────────────────────────────────────────────────────┤
│ urllib3    │ CVE-2026-97687      │          │        │ 2.7.0             │ 2.8.0         │ urllib3: urllib3: Traffic interception via HTTPS proxy TLS │
│            │                     │          │        │                   │               │ configuration override                                     │
│            │                     │          │        │                   │               │ https://avd.aquasec.com/nvd/cve-2026-97687                 │
│            ├─────────────────────┤          │        │                   │               ├────────────────────────────────────────────────────────────┤
│            │ CVE-2026-97689      │          │        │                   │               │ urllib3: urllib3: Denial of Service via unbounded memory   │
│            │                     │          │        │                   │               │ allocation in chunk parser...                              │
│            │                     │          │        │                   │               │ https://avd.aquasec.com/nvd/cve-2026-97689                 │
└────────────┴─────────────────────┴──────────┴────────┴───────────────────┴───────────────┴────────────────────────────────────────────────────────────┘

[exit 0]

### 2
$ kubectl -n project-dev get networkpolicy
No resources found in project-dev namespace.

[exit 0]

### 2
$ kubectl -n default exec curlbox -- curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 http://membership.project-dev.svc.cluster.local:8000/health
http_code=200

[exit 0]

### 2
$ kubectl -n project-dev get networkpolicy
NAME               POD-SELECTOR           AGE
allow-dns          <none>                 6s
allow-monitoring   <none>                 6s
api                app=api                6s
cache              app=cache              6s
db                 app=db                 6s
default-deny-all   <none>                 6s
directory          app=directory          6s
firstservice       app=firstservice       6s
membership         app=membership         6s
membership-check   app=membership-check   6s

[exit 0]

### 2
$ curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 -H Host:\ dev.project.itc532.test http://localhost/
http_code=200

[exit 0]

### 2
$ curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 -H Host:\ dev.project.itc532.test http://localhost/echo
http_code=405

[exit 0]

### 2
$ curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 -H Host:\ dev.project.itc532.test http://localhost/memberships
http_code=405

[exit 0]

### 2
$ curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 -H Host:\ dev.project.itc532.test http://localhost/compute
http_code=404

[exit 0]

### 2
$ curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 -H Host:\ dev.project.itc532.test http://localhost/orders
http_code=405

[exit 0]

### 2
$ kubectl -n default exec curlbox -- curl -s -o /dev/null -w http_code=%\{http_code\}\\n --max-time 5 http://membership.project-dev.svc.cluster.local:8000/health
http_code=000
command terminated with exit code 7

[exit 7]

### 2
$ kubectl get namespace project-dev --show-labels
NAME          STATUS   AGE   LABELS
project-dev   Active   13d   app.kubernetes.io/managed-by=opentofu,environment=dev,kubernetes.io/metadata.name=project-dev,pod-security.kubernetes.io/enforce=restricted,tier=development

[exit 0]

### 2
$ kubectl -n project-dev get pods
NAME                            READY   STATUS      RESTARTS   AGE
api-6cf6d8f6f7-7hgdz            1/1     Running     0          76s
cache-c549c6f5-7lf9v            1/1     Running     0          76s
db-0                            1/1     Running     0          72s
directory-767d475b48-v6ht9      1/1     Running     0          76s
firstservice-5b94c66bd6-jtvtw   1/1     Running     0          76s
membership-check-kzxj8          0/1     Completed   0          75s
membership-f54ff79d4-4lx9m      1/1     Running     0          44s
membership-f54ff79d4-q4s7j      1/1     Running     0          60s
membership-f54ff79d4-tvnf5      1/1     Running     0          76s
membership-f54ff79d4-x7mdf      1/1     Running     0          28s

[exit 0]

### 2
$ kubectl -n project-dev exec deploy/membership -- id
uid=1000(appuser) gid=1000(appuser) groups=1000(appuser)

[exit 0]

### 2
$ kubectl -n project-dev exec deploy/membership -- ls -l /tmp/ready
-rw-r--r-- 1 appuser appuser 0 Dec 13 18:47 /tmp/ready

[exit 0]

### 2
$ kubectl -n project-dev logs job/membership-check
membership-check passed

[exit 0]

### 2
$ kubectl apply -f k8s/tests/privileged-pod.yaml
Error from server (Forbidden): error when creating "k8s/tests/privileged-pod.yaml": pods "privileged-test" is forbidden: violates PodSecurity "restricted:latest": privileged (container "test" must not set securityContext.privileged=true), allowPrivilegeEscalation != false (container "test" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "test" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "test" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "test" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")

[exit 1]

### 2
$ curl -sS --max-time 8 -H Host:\ dev.project.itc532.test http://localhost/health
{"status":"healthy","instance":"api-6cf6d8f6f7-7hgdz:eed646","checks":{"database":true,"cache":true}}
[exit 0]

### 2
$ curl -sS -o /dev/null -w http_code=%\{http_code\}\\n --max-time 8 -H Host:\ dev.project.itc532.test http://localhost/
http_code=200

[exit 0]

### 2
$ curl -sS -o /dev/null -w http_code=%\{http_code\}\\n --max-time 8 -H Host:\ dev.project.itc532.test -H Content-Type:\ application/json -d \{\"message\":\"module\ 7\"\} http://localhost/echo
http_code=200

[exit 0]

### 2
$ curl -sS -o /dev/null -w http_code=%\{http_code\}\\n --max-time 8 -H Host:\ dev.project.itc532.test -H Content-Type:\ application/json -d \{\"club_id\":532\,\"student_name\":\"Demo\ Student\"\,\"student_email\":\"demo@example.test\"\} http://localhost/memberships
http_code=201

[exit 0]

### 2
$ curl -sS -o /dev/null -w http_code=%\{http_code\}\\n --max-time 8 -H Host:\ dev.project.itc532.test http://localhost/compute/42
http_code=200

[exit 0]

### 2
$ curl -sS -o /dev/null -w http_code=%\{http_code\}\\n --max-time 8 -H Host:\ dev.project.itc532.test -H Content-Type:\ application/json -d \{\"club_id\":532\,\"student_name\":\"Demo\ Student\"\,\"student_email\":\"demo@example.test\"\} http://localhost/orders
http_code=201

[exit 0]

### 3
$ ./scripts/verify.sh project-dev
PASS   1  kubectl can read namespace project-dev and its pods
PASS   2  no privileged containers
PASS   3  privilege escalation disabled on every container
PASS   4  every container has a memory limit
PASS   5  NetworkPolicy present in project-dev
PASS   6  Pod Security Admission enforces restricted

[exit 0]

### 3
$ ./scripts/verify.sh project-staging
PASS   1  kubectl can read namespace project-staging and its pods
PASS   2  no privileged containers
FAIL   3  1 container(s) missing allowPrivilegeEscalation: false
PASS   4  every container has a memory limit
FAIL   5  no NetworkPolicy in project-staging
PASS   6  Pod Security Admission enforces baseline

[exit 2]

### 3
$ ./scripts/verify.sh project-prod
PASS   1  kubectl can read namespace project-prod and its pods
PASS   2  no privileged containers
FAIL   3  1 container(s) missing allowPrivilegeEscalation: false
PASS   4  every container has a memory limit
FAIL   5  no NetworkPolicy in project-prod
PASS   6  Pod Security Admission enforces baseline

[exit 2]

### 3
$ sh -c curl\ -s\ http://localhost:9090/api/v1/alerts\ \|\ tr\ \"\,\"\ \"\\n\"\ \|\ grep\ -E\ \"\\\"\(alertname\|state\)\\\"\"
"data":{"alerts":[{"labels":{"alertname":"KubePodNotReady"
"state":"pending"
{"labels":{"alertname":"Watchdog"
"state":"firing"
{"labels":{"alertname":"PrometheusNotConnectedToAlertmanagers"
"state":"pending"

[exit 0]

### 3
$ kubectl -n project-staging get pods
No resources found in project-staging namespace.

[exit 0]

### 3
$ ./scripts/verify.sh project-staging
ERROR  1  no pods in project-staging - NO CHECKS WERE RUN

[exit 70]

### 3
$ kubectl -n project-prod get pods
No resources found in project-prod namespace.

[exit 0]

### 3
$ ./scripts/verify.sh project-prod
ERROR  1  no pods in project-prod - NO CHECKS WERE RUN

[exit 70]

### 3
$ ./scripts/verify.sh project-dev
PASS   1  kubectl can read namespace project-dev and its pods
PASS   2  no privileged containers
PASS   3  privilege escalation disabled on every container
PASS   4  every container has a memory limit
PASS   5  NetworkPolicy present in project-dev
PASS   6  Pod Security Admission enforces restricted

[exit 0]

### 3
$ sh -c curl\ -fsS\ localhost:9090/api/v1/rules\ \|\ jq\ -c\ \'.data.groups\[\].rules\[\]\|select\(.name==\"MembershipUnavailable\"\)\|\{name\,health\,state\}\'
{"name":"MembershipUnavailable","health":"ok","state":"inactive"}

[exit 0]
