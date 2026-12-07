$ kubectl kustomize k8s/overlays/dev
apiVersion: v1
data:
  APP_VERSION: 1.0.0
  CACHE_TTL: "30"
  ENVIRONMENT: development
  VALKEY_URL: valkey://cache:6379/0
kind: ConfigMap
metadata:
  name: api-config
  namespace: project-dev
---
apiVersion: v1
data:
  DATABASE_URL: [redacted]
  POSTGRES_DB: [redacted]
  POSTGRES_PASSWORD: [redacted]
  POSTGRES_USER: [redacted]
kind: Secret
metadata:
  name: db-credentials
  namespace: project-dev
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: project-dev
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: api
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: cache
  namespace: project-dev
spec:
  ports:
  - name: valkey
    port: 6379
    protocol: TCP
    targetPort: 6379
  selector:
    app: cache
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: project-dev
spec:
  ports:
  - name: postgres
    port: 5432
    protocol: TCP
    targetPort: 5432
  selector:
    app: db
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  labels:
    app: db
  name: db-headless
  namespace: project-dev
spec:
  clusterIP: None
  ports:
  - name: postgres
    port: 5432
    protocol: TCP
    targetPort: 5432
  selector:
    app: db
---
apiVersion: v1
kind: Service
metadata:
  name: directory
  namespace: project-dev
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: directory
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: firstservice
  namespace: project-dev
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: firstservice
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: membership
  namespace: project-dev
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: membership
  type: ClusterIP
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: api
  name: api
  namespace: project-dev
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: LOG_LEVEL
          value: debug
        - name: APP_VERSION
          valueFrom:
            configMapKeyRef:
              key: APP_VERSION
              name: api-config
        - name: ENVIRONMENT
          valueFrom:
            configMapKeyRef:
              key: ENVIRONMENT
              name: api-config
        - name: CACHE_TTL
          valueFrom:
            configMapKeyRef:
              key: CACHE_TTL
              name: api-config
        - name: VALKEY_URL
          valueFrom:
            configMapKeyRef:
              key: VALKEY_URL
              name: api-config
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              key: DATABASE_URL
              name: db-credentials
        image: project/api:dev
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: api
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 128Mi
          requests:
            cpu: 25m
            memory: 32Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: cache
  name: cache
  namespace: project-dev
spec:
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
      - command:
        - valkey-server
        - --appendonly
        - "yes"
        image: valkey/valkey:9.1.2-alpine
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - valkey-cli ping | grep -q PONG
          failureThreshold: 6
          initialDelaySeconds: 10
          periodSeconds: 10
          timeoutSeconds: 3
        name: cache
        ports:
        - containerPort: 6379
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - valkey-cli ping | grep -q PONG
          failureThreshold: 3
          periodSeconds: 5
          timeoutSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 192Mi
          requests:
            cpu: 25m
            memory: 32Mi
        volumeMounts:
        - mountPath: /data
          name: valkeydata
      volumes:
      - emptyDir: {}
        name: valkeydata
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: directory
  name: directory
  namespace: project-dev
spec:
  selector:
    matchLabels:
      app: directory
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: directory
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: RELEASE
          value: "2"
        image: project/directory:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: directory
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: firstservice
  name: firstservice
  namespace: project-dev
spec:
  selector:
    matchLabels:
      app: firstservice
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: firstservice
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: RELEASE
          value: "2"
        image: project/firstservice:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: firstservice
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: membership
  name: membership
  namespace: project-dev
spec:
  selector:
    matchLabels:
      app: membership
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: membership
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: LOG_LEVEL
          value: debug
        - name: RELEASE
          value: "2"
        image: project/membership:dev
        imagePullPolicy: IfNotPresent
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: membership
        ports:
        - containerPort: 8000
          name: http
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 200m
            memory: 128Mi
          requests:
            cpu: 25m
            memory: 48Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  labels:
    app: db
  name: db
  namespace: project-dev
spec:
  selector:
    matchLabels:
      app: db
  serviceName: db-headless
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
      - env:
        - name: POSTGRES_USER
          valueFrom:
            secretKeyRef:
              key: POSTGRES_USER
              name: db-credentials
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              key: POSTGRES_PASSWORD
              name: db-credentials
        - name: POSTGRES_DB
          valueFrom:
            secretKeyRef:
              key: POSTGRES_DB
              name: db-credentials
        image: postgres:18.6-alpine
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"
          failureThreshold: 6
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 3
        name: db
        ports:
        - containerPort: 5432
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"
          failureThreshold: 3
          initialDelaySeconds: 5
          periodSeconds: 5
          timeoutSeconds: 3
        resources:
          limits:
            cpu: 750m
            memory: 512Mi
          requests:
            cpu: 100m
            memory: 128Mi
        volumeMounts:
        - mountPath: /var/lib/postgresql
          name: pgdata
  volumeClaimTemplates:
  - metadata:
      name: pgdata
    spec:
      accessModes:
      - ReadWriteOnce
      resources:
        requests:
          storage: 500Mi
      storageClassName: local-path
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: membership
  namespace: project-dev
spec:
  maxReplicas: 6
  metrics:
  - resource:
      name: cpu
      target:
        averageUtilization: 50
        type: Utilization
    type: Resource
  minReplicas: 1
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: membership
---
apiVersion: batch/v1
kind: Job
metadata:
  name: membership-check
  namespace: project-dev
spec:
  backoffLimit: 6
  template:
    metadata:
      labels:
        app: membership-check
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - |
          wget -q -O - http://membership:8000/health |
            grep -q '"status":"healthy"' &&
            echo "membership-check passed"
        image: busybox:1.38.0
        name: check
        resources:
          limits:
            cpu: 200m
            memory: 32Mi
          requests:
            cpu: 50m
            memory: 16Mi
      restartPolicy: OnFailure
  ttlSecondsAfterFinished: 600
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: project-ingress
  namespace: project-dev
spec:
  ingressClassName: traefik
  rules:
  - host: dev.project.itc532.test
    http:
      paths:
      - backend:
          service:
            name: api
            port:
              number: 8000
        path: /
        pathType: Prefix
      - backend:
          service:
            name: firstservice
            port:
              number: 8000
        path: /echo
        pathType: Prefix
      - backend:
          service:
            name: membership
            port:
              number: 8000
        path: /memberships
        pathType: Prefix
      - backend:
          service:
            name: directory
            port:
              number: 8000
        path: /compute
        pathType: Prefix
      - backend:
          service:
            name: directory
            port:
              number: 8000
        path: /orders
        pathType: Prefix
[exit 0]

$ kubectl kustomize k8s/overlays/staging
apiVersion: v1
data:
  APP_VERSION: 1.0.0
  CACHE_TTL: "30"
  ENVIRONMENT: development
  VALKEY_URL: valkey://cache:6379/0
kind: ConfigMap
metadata:
  name: api-config
  namespace: project-staging
---
apiVersion: v1
data:
  DATABASE_URL: [redacted]
  POSTGRES_DB: [redacted]
  POSTGRES_PASSWORD: [redacted]
  POSTGRES_USER: [redacted]
kind: Secret
metadata:
  name: db-credentials
  namespace: project-staging
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: project-staging
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: api
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: cache
  namespace: project-staging
spec:
  ports:
  - name: valkey
    port: 6379
    protocol: TCP
    targetPort: 6379
  selector:
    app: cache
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: project-staging
spec:
  ports:
  - name: postgres
    port: 5432
    protocol: TCP
    targetPort: 5432
  selector:
    app: db
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  labels:
    app: db
  name: db-headless
  namespace: project-staging
spec:
  clusterIP: None
  ports:
  - name: postgres
    port: 5432
    protocol: TCP
    targetPort: 5432
  selector:
    app: db
---
apiVersion: v1
kind: Service
metadata:
  name: directory
  namespace: project-staging
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: directory
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: firstservice
  namespace: project-staging
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: firstservice
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: membership
  namespace: project-staging
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: membership
  type: ClusterIP
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: api
  name: api
  namespace: project-staging
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: LOG_LEVEL
          value: info
        - name: APP_VERSION
          valueFrom:
            configMapKeyRef:
              key: APP_VERSION
              name: api-config
        - name: ENVIRONMENT
          valueFrom:
            configMapKeyRef:
              key: ENVIRONMENT
              name: api-config
        - name: CACHE_TTL
          valueFrom:
            configMapKeyRef:
              key: CACHE_TTL
              name: api-config
        - name: VALKEY_URL
          valueFrom:
            configMapKeyRef:
              key: VALKEY_URL
              name: api-config
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              key: DATABASE_URL
              name: db-credentials
        image: project/api:rc1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: api
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 300m
            memory: 192Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: cache
  name: cache
  namespace: project-staging
spec:
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
      - command:
        - valkey-server
        - --appendonly
        - "yes"
        image: valkey/valkey:9.1.2-alpine
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - valkey-cli ping | grep -q PONG
          failureThreshold: 6
          initialDelaySeconds: 10
          periodSeconds: 10
          timeoutSeconds: 3
        name: cache
        ports:
        - containerPort: 6379
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - valkey-cli ping | grep -q PONG
          failureThreshold: 3
          periodSeconds: 5
          timeoutSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 192Mi
          requests:
            cpu: 25m
            memory: 32Mi
        volumeMounts:
        - mountPath: /data
          name: valkeydata
      volumes:
      - emptyDir: {}
        name: valkeydata
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: directory
  name: directory
  namespace: project-staging
spec:
  selector:
    matchLabels:
      app: directory
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: directory
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: RELEASE
          value: "2"
        image: project/directory:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: directory
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: firstservice
  name: firstservice
  namespace: project-staging
spec:
  selector:
    matchLabels:
      app: firstservice
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: firstservice
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: RELEASE
          value: "2"
        image: project/firstservice:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: firstservice
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: membership
  name: membership
  namespace: project-staging
spec:
  selector:
    matchLabels:
      app: membership
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: membership
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: LOG_LEVEL
          value: info
        - name: RELEASE
          value: "2"
        image: project/membership:rc1
        imagePullPolicy: IfNotPresent
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: membership
        ports:
        - containerPort: 8000
          name: http
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 300m
            memory: 192Mi
          requests:
            cpu: 40m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  labels:
    app: db
  name: db
  namespace: project-staging
spec:
  selector:
    matchLabels:
      app: db
  serviceName: db-headless
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
      - env:
        - name: POSTGRES_USER
          valueFrom:
            secretKeyRef:
              key: POSTGRES_USER
              name: db-credentials
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              key: POSTGRES_PASSWORD
              name: db-credentials
        - name: POSTGRES_DB
          valueFrom:
            secretKeyRef:
              key: POSTGRES_DB
              name: db-credentials
        image: postgres:18.6-alpine
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"
          failureThreshold: 6
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 3
        name: db
        ports:
        - containerPort: 5432
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"
          failureThreshold: 3
          initialDelaySeconds: 5
          periodSeconds: 5
          timeoutSeconds: 3
        resources:
          limits:
            cpu: 750m
            memory: 512Mi
          requests:
            cpu: 100m
            memory: 128Mi
        volumeMounts:
        - mountPath: /var/lib/postgresql
          name: pgdata
  volumeClaimTemplates:
  - metadata:
      name: pgdata
    spec:
      accessModes:
      - ReadWriteOnce
      resources:
        requests:
          storage: 500Mi
      storageClassName: local-path
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: membership
  namespace: project-staging
spec:
  maxReplicas: 6
  metrics:
  - resource:
      name: cpu
      target:
        averageUtilization: 50
        type: Utilization
    type: Resource
  minReplicas: 2
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: membership
---
apiVersion: batch/v1
kind: Job
metadata:
  name: membership-check
  namespace: project-staging
spec:
  backoffLimit: 6
  template:
    metadata:
      labels:
        app: membership-check
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - |
          wget -q -O - http://membership:8000/health |
            grep -q '"status":"healthy"' &&
            echo "membership-check passed"
        image: busybox:1.38.0
        name: check
        resources:
          limits:
            cpu: 200m
            memory: 32Mi
          requests:
            cpu: 50m
            memory: 16Mi
      restartPolicy: OnFailure
  ttlSecondsAfterFinished: 600
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: project-ingress
  namespace: project-staging
spec:
  ingressClassName: traefik
  rules:
  - host: staging.project.itc532.test
    http:
      paths:
      - backend:
          service:
            name: api
            port:
              number: 8000
        path: /
        pathType: Prefix
      - backend:
          service:
            name: firstservice
            port:
              number: 8000
        path: /echo
        pathType: Prefix
      - backend:
          service:
            name: membership
            port:
              number: 8000
        path: /memberships
        pathType: Prefix
      - backend:
          service:
            name: directory
            port:
              number: 8000
        path: /compute
        pathType: Prefix
      - backend:
          service:
            name: directory
            port:
              number: 8000
        path: /orders
        pathType: Prefix
[exit 0]

$ kubectl kustomize k8s/overlays/prod
apiVersion: v1
data:
  APP_VERSION: 1.0.0
  CACHE_TTL: "30"
  ENVIRONMENT: development
  VALKEY_URL: valkey://cache:6379/0
kind: ConfigMap
metadata:
  name: api-config
  namespace: project-prod
---
apiVersion: v1
data:
  DATABASE_URL: [redacted]
  POSTGRES_DB: [redacted]
  POSTGRES_PASSWORD: [redacted]
  POSTGRES_USER: [redacted]
kind: Secret
metadata:
  name: db-credentials
  namespace: project-prod
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: project-prod
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: api
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: cache
  namespace: project-prod
spec:
  ports:
  - name: valkey
    port: 6379
    protocol: TCP
    targetPort: 6379
  selector:
    app: cache
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: project-prod
spec:
  ports:
  - name: postgres
    port: 5432
    protocol: TCP
    targetPort: 5432
  selector:
    app: db
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  labels:
    app: db
  name: db-headless
  namespace: project-prod
spec:
  clusterIP: None
  ports:
  - name: postgres
    port: 5432
    protocol: TCP
    targetPort: 5432
  selector:
    app: db
---
apiVersion: v1
kind: Service
metadata:
  name: directory
  namespace: project-prod
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: directory
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: firstservice
  namespace: project-prod
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: firstservice
  type: ClusterIP
---
apiVersion: v1
kind: Service
metadata:
  name: membership
  namespace: project-prod
spec:
  ports:
  - name: http
    port: 8000
    protocol: TCP
    targetPort: 8000
  selector:
    app: membership
  type: ClusterIP
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: api
  name: api
  namespace: project-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: LOG_LEVEL
          value: warn
        - name: APP_VERSION
          valueFrom:
            configMapKeyRef:
              key: APP_VERSION
              name: api-config
        - name: ENVIRONMENT
          valueFrom:
            configMapKeyRef:
              key: ENVIRONMENT
              name: api-config
        - name: CACHE_TTL
          valueFrom:
            configMapKeyRef:
              key: CACHE_TTL
              name: api-config
        - name: VALKEY_URL
          valueFrom:
            configMapKeyRef:
              key: VALKEY_URL
              name: api-config
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              key: DATABASE_URL
              name: db-credentials
        image: project/api:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: api
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 500m
            memory: 256Mi
          requests:
            cpu: 75m
            memory: 96Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: cache
  name: cache
  namespace: project-prod
spec:
  selector:
    matchLabels:
      app: cache
  template:
    metadata:
      labels:
        app: cache
    spec:
      containers:
      - command:
        - valkey-server
        - --appendonly
        - "yes"
        image: valkey/valkey:9.1.2-alpine
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - valkey-cli ping | grep -q PONG
          failureThreshold: 6
          initialDelaySeconds: 10
          periodSeconds: 10
          timeoutSeconds: 3
        name: cache
        ports:
        - containerPort: 6379
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - valkey-cli ping | grep -q PONG
          failureThreshold: 3
          periodSeconds: 5
          timeoutSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 192Mi
          requests:
            cpu: 25m
            memory: 32Mi
        volumeMounts:
        - mountPath: /data
          name: valkeydata
      volumes:
      - emptyDir: {}
        name: valkeydata
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: directory
  name: directory
  namespace: project-prod
spec:
  selector:
    matchLabels:
      app: directory
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: directory
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: RELEASE
          value: "2"
        image: project/directory:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: directory
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: firstservice
  name: firstservice
  namespace: project-prod
spec:
  selector:
    matchLabels:
      app: firstservice
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: firstservice
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: RELEASE
          value: "2"
        image: project/firstservice:v1
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: firstservice
        ports:
        - containerPort: 8000
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 250m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 64Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: membership
  name: membership
  namespace: project-prod
spec:
  selector:
    matchLabels:
      app: membership
  strategy:
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: membership
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - touch /tmp/ready && exec uvicorn app:app --host 0.0.0.0 --port 8000
        env:
        - name: LOG_LEVEL
          value: warn
        - name: RELEASE
          value: "2"
        image: project/membership:v1
        imagePullPolicy: IfNotPresent
        livenessProbe:
          failureThreshold: 6
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 10
          timeoutSeconds: 2
        name: membership
        ports:
        - containerPort: 8000
          name: http
        readinessProbe:
          exec:
            command:
            - test
            - -f
            - /tmp/ready
          failureThreshold: 2
          initialDelaySeconds: 2
          periodSeconds: 3
        resources:
          limits:
            cpu: 400m
            memory: 256Mi
          requests:
            cpu: 50m
            memory: 96Mi
        startupProbe:
          failureThreshold: 20
          httpGet:
            path: /health
            port: 8000
          periodSeconds: 3
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  labels:
    app: db
  name: db
  namespace: project-prod
spec:
  selector:
    matchLabels:
      app: db
  serviceName: db-headless
  template:
    metadata:
      labels:
        app: db
    spec:
      containers:
      - env:
        - name: POSTGRES_USER
          valueFrom:
            secretKeyRef:
              key: POSTGRES_USER
              name: db-credentials
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              key: POSTGRES_PASSWORD
              name: db-credentials
        - name: POSTGRES_DB
          valueFrom:
            secretKeyRef:
              key: POSTGRES_DB
              name: db-credentials
        image: postgres:18.6-alpine
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"
          failureThreshold: 6
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 3
        name: db
        ports:
        - containerPort: 5432
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"
          failureThreshold: 3
          initialDelaySeconds: 5
          periodSeconds: 5
          timeoutSeconds: 3
        resources:
          limits:
            cpu: 750m
            memory: 512Mi
          requests:
            cpu: 100m
            memory: 128Mi
        volumeMounts:
        - mountPath: /var/lib/postgresql
          name: pgdata
  volumeClaimTemplates:
  - metadata:
      name: pgdata
    spec:
      accessModes:
      - ReadWriteOnce
      resources:
        requests:
          storage: 500Mi
      storageClassName: local-path
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: membership
  namespace: project-prod
spec:
  maxReplicas: 6
  metrics:
  - resource:
      name: cpu
      target:
        averageUtilization: 50
        type: Utilization
    type: Resource
  minReplicas: 3
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: membership
---
apiVersion: batch/v1
kind: Job
metadata:
  name: membership-check
  namespace: project-prod
spec:
  backoffLimit: 6
  template:
    metadata:
      labels:
        app: membership-check
    spec:
      containers:
      - command:
        - /bin/sh
        - -c
        - |
          wget -q -O - http://membership:8000/health |
            grep -q '"status":"healthy"' &&
            echo "membership-check passed"
        image: busybox:1.38.0
        name: check
        resources:
          limits:
            cpu: 200m
            memory: 32Mi
          requests:
            cpu: 50m
            memory: 16Mi
      restartPolicy: OnFailure
  ttlSecondsAfterFinished: 600
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: project-ingress
  namespace: project-prod
spec:
  ingressClassName: traefik
  rules:
  - host: prod.project.itc532.test
    http:
      paths:
      - backend:
          service:
            name: api
            port:
              number: 8000
        path: /
        pathType: Prefix
      - backend:
          service:
            name: firstservice
            port:
              number: 8000
        path: /echo
        pathType: Prefix
      - backend:
          service:
            name: membership
            port:
              number: 8000
        path: /memberships
        pathType: Prefix
      - backend:
          service:
            name: directory
            port:
              number: 8000
        path: /compute
        pathType: Prefix
      - backend:
          service:
            name: directory
            port:
              number: 8000
        path: /orders
        pathType: Prefix
[exit 0]

$ ./scripts/deploy.sh dev

Initializing the backend...

Successfully configured the backend "kubernetes"! OpenTofu will automatically
use this backend unless the backend configuration changes.
Initializing modules...
- api_env in ../../modules/settings
- app_env in ../../modules/settings

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Installing hashicorp/kubernetes v3.3.0...
- Installed hashicorp/kubernetes v3.3.0 (unauthenticated)

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Switched to workspace "dev".
Success! The configuration is valid.
kubernetes_namespace_v1.env: Refreshing state... [id=project-dev]
kubernetes_resource_quota_v1.env: Refreshing state... [id=project-dev/project-quota]
kubernetes_limit_range_v1.env: Refreshing state... [id=project-dev/project-limits]
module.app_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-dev/app-env]
module.api_env.kubernetes_secret_v1.this: Refreshing state... [id=project-dev/api-env]
module.app_env.kubernetes_secret_v1.this: Refreshing state... [id=project-dev/app-env]
module.api_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-dev/api-env]

No changes. Your infrastructure matches the configuration.
PLAN EXITED 0, NO CHANGES FOR dev

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-dev"
settings_config_maps = [
  "app-env",
  "api-env",
]
configmap/api-config created
secret/db-credentials created
service/api created
service/cache created
service/db created
service/db-headless created
service/directory created
service/firstservice created
service/membership created
deployment.apps/api created
deployment.apps/cache created
deployment.apps/directory created
deployment.apps/firstservice created
deployment.apps/membership created
statefulset.apps/db created
horizontalpodautoscaler.autoscaling/membership created
job.batch/membership-check created
ingress.networking.k8s.io/project-ingress created
[exit 0]

$ ./scripts/deploy.sh staging

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Switched to workspace "staging".
Success! The configuration is valid.
kubernetes_namespace_v1.env: Refreshing state... [id=project-staging]
kubernetes_limit_range_v1.env: Refreshing state... [id=project-staging/project-limits]
kubernetes_resource_quota_v1.env: Refreshing state... [id=project-staging/project-quota]
module.app_env.kubernetes_secret_v1.this: Refreshing state... [id=project-staging/app-env]
module.api_env.kubernetes_secret_v1.this: Refreshing state... [id=project-staging/api-env]
module.api_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-staging/api-env]
module.app_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-staging/app-env]

No changes. Your infrastructure matches the configuration.
PLAN EXITED 0, NO CHANGES FOR staging

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-staging"
settings_config_maps = [
  "app-env",
  "api-env",
]
configmap/api-config created
secret/db-credentials created
service/api created
service/cache created
service/db created
service/db-headless created
service/directory created
service/firstservice created
service/membership created
deployment.apps/api created
deployment.apps/cache created
deployment.apps/directory created
deployment.apps/firstservice created
deployment.apps/membership created
statefulset.apps/db created
horizontalpodautoscaler.autoscaling/membership created
job.batch/membership-check created
ingress.networking.k8s.io/project-ingress created
[exit 0]

$ ./scripts/deploy.sh prod

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Switched to workspace "prod".
Success! The configuration is valid.
kubernetes_namespace_v1.env: Refreshing state... [id=project-prod]
kubernetes_resource_quota_v1.env: Refreshing state... [id=project-prod/project-quota]
kubernetes_limit_range_v1.env: Refreshing state... [id=project-prod/project-limits]
module.api_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-prod/api-env]
module.app_env.kubernetes_secret_v1.this: Refreshing state... [id=project-prod/app-env]
module.app_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-prod/app-env]
module.api_env.kubernetes_secret_v1.this: Refreshing state... [id=project-prod/api-env]

No changes. Your infrastructure matches the configuration.
PLAN EXITED 0, NO CHANGES FOR prod

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-prod"
settings_config_maps = [
  "app-env",
  "api-env",
]
configmap/api-config created
secret/db-credentials created
service/api created
service/cache created
service/db created
service/db-headless created
service/directory created
service/firstservice created
service/membership created
deployment.apps/api created
deployment.apps/cache created
deployment.apps/directory created
deployment.apps/firstservice created
deployment.apps/membership created
statefulset.apps/db created
horizontalpodautoscaler.autoscaling/membership created
job.batch/membership-check created
ingress.networking.k8s.io/project-ingress created
[exit 0]

$ kubectl -n project-dev get deploy\,statefulset
NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/api            1/1     1            1           26s
deployment.apps/cache          1/1     1            1           26s
deployment.apps/directory      1/1     1            1           26s
deployment.apps/firstservice   1/1     1            1           26s
deployment.apps/membership     1/1     1            1           26s

NAME                  READY   AGE
statefulset.apps/db   1/1     26s
[exit 0]

$ kubectl -n project-staging get deploy\,statefulset
NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/api            2/2     2            2           31s
deployment.apps/cache          1/1     1            1           31s
deployment.apps/directory      1/1     1            1           31s
deployment.apps/firstservice   1/1     1            1           31s
deployment.apps/membership     2/2     2            2           31s

NAME                  READY   AGE
statefulset.apps/db   1/1     31s
[exit 0]

$ kubectl -n project-prod get deploy\,statefulset
NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/api            3/3     3            3           44s
deployment.apps/cache          1/1     1            1           44s
deployment.apps/directory      1/1     1            1           44s
deployment.apps/firstservice   1/1     1            1           44s
deployment.apps/membership     3/3     3            3           44s

NAME                  READY   AGE
statefulset.apps/db   1/1     44s
[exit 0]

$ kubectl get pvc -A
NAMESPACE         NAME          STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
project-dev       pgdata-db-0   Bound    pvc-4f62367e-db71-4035-bf92-dfa7b7ab09b7   500Mi      RWO            local-path     <unset>                 56s
project-prod      pgdata-db-0   Bound    pvc-f0754f6c-e8e8-4cd6-803f-7961d3ff18b4   500Mi      RWO            local-path     <unset>                 47s
project-staging   pgdata-db-0   Bound    pvc-6103f02d-57b0-46c7-b96e-16720f8e7d44   500Mi      RWO            local-path     <unset>                 52s
project           pgdata-db-0   Bound    pvc-ebe73863-cb26-4c02-ab15-f17a49c9506f   500Mi      RWO            local-path     <unset>                 13d
[exit 0]

$ kubectl get ingress -A
NAMESPACE         NAME              CLASS     HOSTS                         ADDRESS         PORTS   AGE
project-dev       project-ingress   traefik   dev.project.itc532.test       192.168.127.2   80      58s
project-prod      project-ingress   traefik   prod.project.itc532.test      192.168.127.2   80      49s
project-staging   project-ingress   traefik   staging.project.itc532.test   192.168.127.2   80      54s
project           project-ingress   traefik   *                             192.168.127.2   80      13d
[exit 0]

$ ./scripts/deploy.sh teardown staging

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Switched to workspace "staging".
configmap "api-config" deleted from project-staging namespace
secret "db-credentials" deleted from project-staging namespace
service "api" deleted from project-staging namespace
service "cache" deleted from project-staging namespace
service "db" deleted from project-staging namespace
service "db-headless" deleted from project-staging namespace
service "directory" deleted from project-staging namespace
service "firstservice" deleted from project-staging namespace
service "membership" deleted from project-staging namespace
deployment.apps "api" deleted from project-staging namespace
deployment.apps "cache" deleted from project-staging namespace
deployment.apps "directory" deleted from project-staging namespace
deployment.apps "firstservice" deleted from project-staging namespace
deployment.apps "membership" deleted from project-staging namespace
statefulset.apps "db" deleted from project-staging namespace
horizontalpodautoscaler.autoscaling "membership" deleted from project-staging namespace
job.batch "membership-check" deleted from project-staging namespace
ingress.networking.k8s.io "project-ingress" deleted from project-staging namespace
kubernetes_namespace_v1.env: Refreshing state... [id=project-staging]
kubernetes_limit_range_v1.env: Refreshing state... [id=project-staging/project-limits]
kubernetes_resource_quota_v1.env: Refreshing state... [id=project-staging/project-quota]
module.app_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-staging/app-env]
module.api_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-staging/api-env]
module.app_env.kubernetes_secret_v1.this: Refreshing state... [id=project-staging/app-env]
module.api_env.kubernetes_secret_v1.this: Refreshing state... [id=project-staging/api-env]

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  - destroy

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be destroyed
  - resource "kubernetes_limit_range_v1" "env" {
      - id = "project-staging/project-limits" -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "staging"
            } -> null
          - name             = "project-limits" -> null
          - namespace        = "project-staging" -> null
          - resource_version = "65225" -> null
          - uid              = "c1778fe9-42aa-45b0-af5b-0295c1b4c152" -> null
        }

      - spec {
          - limit {
              - default                 = {
                  - "cpu"    = "300m"
                  - "memory" = "256Mi"
                } -> null
              - default_request         = {
                  - "cpu"    = "50m"
                  - "memory" = "64Mi"
                } -> null
              - max                     = {} -> null
              - max_limit_request_ratio = {} -> null
              - min                     = {} -> null
              - type                    = "Container" -> null
            }
        }
    }

  # kubernetes_namespace_v1.env will be destroyed
  - resource "kubernetes_namespace_v1" "env" {
      - id                               = "project-staging" -> null
      - wait_for_default_service_account = false -> null

      - metadata {
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by"       = "opentofu"
              - "environment"                        = "staging"
              - "pod-security.kubernetes.io/enforce" = "baseline"
              - "tier"                               = "pre-production"
            } -> null
          - name             = "project-staging" -> null
          - resource_version = "65220" -> null
          - uid              = "5ab6044e-d8cd-49e3-ab9c-99b1d0d562b3" -> null
        }
    }

  # kubernetes_resource_quota_v1.env will be destroyed
  - resource "kubernetes_resource_quota_v1" "env" {
      - id = "project-staging/project-quota" -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "staging"
            } -> null
          - name             = "project-quota" -> null
          - namespace        = "project-staging" -> null
          - resource_version = "87825" -> null
          - uid              = "28ffee75-dbe6-4629-87cf-3d6970a15176" -> null
        }

      - spec {
          - hard   = {
              - "pods" = "30"
            } -> null
          - scopes = [] -> null
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be destroyed
  - resource "kubernetes_config_map_v1" "this" {
      - binary_data = {} -> null
      - data        = {
          - "SERVICE" = "api"
        } -> null
      - id          = "project-staging/api-env" -> null
      - immutable   = false -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "staging"
            } -> null
          - name             = "api-env" -> null
          - namespace        = "project-staging" -> null
          - resource_version = "65223" -> null
          - uid              = "e0920233-4a2f-46ea-a84e-50d671e27a63" -> null
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be destroyed
  - resource "kubernetes_secret_v1" "this" {
      - binary_data_wo                 = (write-only attribute) -> null
      - data                           = (sensitive value) -> null
      - data_wo                        = (write-only attribute) -> null
      - id                             = "project-staging/api-env" -> null
      - immutable                      = false -> null
      - type                           = "Opaque" -> null
      - wait_for_service_account_token = true -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "staging"
            } -> null
          - name             = "api-env" -> null
          - namespace        = "project-staging" -> null
          - resource_version = "65228" -> null
          - uid              = "39bc6eb4-6c6e-4384-9817-420934319ce1" -> null
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be destroyed
  - resource "kubernetes_config_map_v1" "this" {
      - binary_data = {} -> null
      - data        = {
          - "ENVIRONMENT" = "staging"
          - "TIER"        = "pre-production"
        } -> null
      - id          = "project-staging/app-env" -> null
      - immutable   = false -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "staging"
            } -> null
          - name             = "app-env" -> null
          - namespace        = "project-staging" -> null
          - resource_version = "65229" -> null
          - uid              = "e14380b1-7515-41b3-8988-372ddce62f9f" -> null
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be destroyed
  - resource "kubernetes_secret_v1" "this" {
      - binary_data_wo                 = (write-only attribute) -> null
      - data                           = (sensitive value) -> null
      - data_wo                        = (write-only attribute) -> null
      - id                             = "project-staging/app-env" -> null
      - immutable                      = false -> null
      - type                           = "Opaque" -> null
      - wait_for_service_account_token = true -> null

      - metadata {
          - annotations      = {} -> null
          - generation       = 0 -> null
          - labels           = {
              - "app.kubernetes.io/managed-by" = "opentofu"
              - "environment"                  = "staging"
            } -> null
          - name             = "app-env" -> null
          - namespace        = "project-staging" -> null
          - resource_version = "65224" -> null
          - uid              = "5c8a9791-0fb6-40ea-a1bd-5656ef8f01b0" -> null
        }
    }

Plan: 0 to add, 0 to change, 7 to destroy.

Changes to Outputs:
  - namespace            = "project-staging" -> null
  - settings_config_maps = [
      - "app-env",
      - "api-env",
    ] -> null
kubernetes_limit_range_v1.env: Destroying... [id=project-staging/project-limits]
kubernetes_resource_quota_v1.env: Destroying... [id=project-staging/project-quota]
module.api_env.kubernetes_secret_v1.this: Destroying... [id=project-staging/api-env]
module.app_env.kubernetes_secret_v1.this: Destroying... [id=project-staging/app-env]
module.app_env.kubernetes_config_map_v1.this: Destroying... [id=project-staging/app-env]
module.api_env.kubernetes_config_map_v1.this: Destroying... [id=project-staging/api-env]
module.api_env.kubernetes_config_map_v1.this: Destruction complete after 0s
module.app_env.kubernetes_config_map_v1.this: Destruction complete after 0s
kubernetes_resource_quota_v1.env: Destruction complete after 0s
kubernetes_limit_range_v1.env: Destruction complete after 0s
module.app_env.kubernetes_secret_v1.this: Destruction complete after 0s
module.api_env.kubernetes_secret_v1.this: Destruction complete after 0s
kubernetes_namespace_v1.env: Destroying... [id=project-staging]
kubernetes_namespace_v1.env: Still destroying... [id=project-staging, 10s elapsed]
kubernetes_namespace_v1.env: Destruction complete after 12s

Destroy complete! Resources: 7 destroyed.
teardown of staging complete
[exit 0]

$ kubectl get namespace project-staging
Error from server (NotFound): namespaces "project-staging" not found
[exit 1]

$ ./scripts/deploy.sh staging

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Success! The configuration is valid.

OpenTofu used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

OpenTofu will perform the following actions:

  # kubernetes_limit_range_v1.env will be created
  + resource "kubernetes_limit_range_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "project-limits"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + limit {
              + default         = {
                  + "cpu"    = "300m"
                  + "memory" = "256Mi"
                }
              + default_request = {
                  + "cpu"    = "50m"
                  + "memory" = "64Mi"
                }
              + type            = "Container"
            }
        }
    }

  # kubernetes_namespace_v1.env will be created
  + resource "kubernetes_namespace_v1" "env" {
      + id                               = (known after apply)
      + wait_for_default_service_account = false

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by"       = "opentofu"
              + "environment"                        = "staging"
              + "pod-security.kubernetes.io/enforce" = "baseline"
              + "tier"                               = "pre-production"
            }
          + name             = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # kubernetes_resource_quota_v1.env will be created
  + resource "kubernetes_resource_quota_v1" "env" {
      + id = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "project-quota"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + hard = {
              + "pods" = "30"
            }
        }
    }

  # module.api_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "SERVICE" = "api"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "api-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.api_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "api-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_config_map_v1.this will be created
  + resource "kubernetes_config_map_v1" "this" {
      + data = {
          + "ENVIRONMENT" = "staging"
          + "TIER"        = "pre-production"
        }
      + id   = (known after apply)

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "app-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

  # module.app_env.kubernetes_secret_v1.this will be created
  + resource "kubernetes_secret_v1" "this" {
      + binary_data_wo                 = (write-only attribute)
      + data                           = (sensitive value)
      + data_wo                        = (write-only attribute)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app.kubernetes.io/managed-by" = "opentofu"
              + "environment"                  = "staging"
            }
          + name             = "app-env"
          + namespace        = "project-staging"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

Plan: 7 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + namespace            = "project-staging"
  + settings_config_maps = [
      + "app-env",
      + "api-env",
    ]

─────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    tofu apply "tfplan"
PLAN EXITED 2, CHANGES DETECTED
kubernetes_namespace_v1.env: Creating...
kubernetes_namespace_v1.env: Creation complete after 0s [id=project-staging]
kubernetes_resource_quota_v1.env: Creating...
kubernetes_limit_range_v1.env: Creating...
module.app_env.kubernetes_config_map_v1.this: Creating...
module.api_env.kubernetes_config_map_v1.this: Creating...
module.app_env.kubernetes_secret_v1.this: Creating...
module.api_env.kubernetes_secret_v1.this: Creating...
module.app_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-staging/app-env]
module.api_env.kubernetes_config_map_v1.this: Creation complete after 0s [id=project-staging/api-env]
module.app_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-staging/app-env]
module.api_env.kubernetes_secret_v1.this: Creation complete after 0s [id=project-staging/api-env]
kubernetes_limit_range_v1.env: Creation complete after 0s [id=project-staging/project-limits]
kubernetes_resource_quota_v1.env: Creation complete after 0s [id=project-staging/project-quota]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-staging"
settings_config_maps = [
  "app-env",
  "api-env",
]
configmap/api-config created
secret/db-credentials created
service/api created
service/cache created
service/db created
service/db-headless created
service/directory created
service/firstservice created
service/membership created
deployment.apps/api created
deployment.apps/cache created
deployment.apps/directory created
deployment.apps/firstservice created
deployment.apps/membership created
statefulset.apps/db created
horizontalpodautoscaler.autoscaling/membership created
job.batch/membership-check created
ingress.networking.k8s.io/project-ingress created
[exit 0]

$ kubectl -n project-staging get deploy\,statefulset
NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/api            2/2     2            2           25s
deployment.apps/cache          1/1     1            1           25s
deployment.apps/directory      1/1     1            1           25s
deployment.apps/firstservice   1/1     1            1           25s
deployment.apps/membership     2/2     2            2           25s

NAME                  READY   AGE
statefulset.apps/db   1/1     25s
[exit 0]

$ ./scripts/deploy.sh dev

Initializing the backend...
Initializing modules...

Initializing provider plugins...
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Using previously-installed hashicorp/kubernetes v3.3.0

OpenTofu has been successfully initialized!

You may now begin working with OpenTofu. Try running "tofu plan" to see
any changes that are required for your infrastructure. All OpenTofu commands
should now work.

If you ever set or change modules or backend configuration for OpenTofu,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
Switched to workspace "dev".
Success! The configuration is valid.
kubernetes_namespace_v1.env: Refreshing state... [id=project-dev]
module.app_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-dev/app-env]
kubernetes_resource_quota_v1.env: Refreshing state... [id=project-dev/project-quota]
kubernetes_limit_range_v1.env: Refreshing state... [id=project-dev/project-limits]
module.api_env.kubernetes_secret_v1.this: Refreshing state... [id=project-dev/api-env]
module.app_env.kubernetes_secret_v1.this: Refreshing state... [id=project-dev/app-env]
module.api_env.kubernetes_config_map_v1.this: Refreshing state... [id=project-dev/api-env]

No changes. Your infrastructure matches the configuration.
PLAN EXITED 0, NO CHANGES FOR dev

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

namespace = "project-dev"
settings_config_maps = [
  "app-env",
  "api-env",
]
configmap/api-config unchanged
secret/db-credentials unchanged
service/api unchanged
service/cache unchanged
service/db unchanged
service/db-headless unchanged
service/directory unchanged
service/firstservice unchanged
service/membership unchanged
deployment.apps/api unchanged
deployment.apps/cache unchanged
deployment.apps/directory unchanged
deployment.apps/firstservice unchanged
deployment.apps/membership unchanged
statefulset.apps/db configured
horizontalpodautoscaler.autoscaling/membership unchanged
job.batch/membership-check unchanged
ingress.networking.k8s.io/project-ingress unchanged
[exit 0]
