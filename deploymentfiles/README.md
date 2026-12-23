# Music Store on EKS

Not yet tested on a cluster. Best used on a new cluster or after removing the old app.

## Check first
- Ports: every app is set to 8080. Check each Dockerfile and change `containerPort`.
- Env vars: only order and catalog have database settings. Copy any other `env:` entries
  from your working musicrepo-all.yaml.
- Tables: if your old file created tables (init SQL), copy that too. A new database is empty.
- Images: inventory, shipping and frontend are assumed to be chakalimurali/musicrepo:<name>.
- The load generator is left out.
- Capacity: at least 18 app/database pods, plus monitoring. Use 4 or more medium nodes.

## A. Cluster add-ons (once)
EBS CSI driver: same commands as you used before. Then (PowerShell):

    $CLUSTER="murali-eks-learning"; $REGION="us-east-1"
    $ACCOUNT=(aws sts get-caller-identity --query Account --output text)
    $VPC=(aws eks describe-cluster --name $CLUSTER --region $REGION --query "cluster.resourcesVpcConfig.vpcId" --output text)
    aws ec2 describe-vpcs --vpc-ids $VPC --region $REGION --query "Vpcs[0].CidrBlock"   # put in 11-networkpolicy.yml

    # Metrics Server (needed by HPA)
    aws eks create-addon --cluster-name $CLUSTER --region $REGION --addon-name metrics-server

    # Turn on NetworkPolicy
    '{"enableNetworkPolicy":"true"}' | Set-Content netpol.json -Encoding ascii
    aws eks update-addon --cluster-name $CLUSTER --region $REGION --addon-name vpc-cni --configuration-values file://netpol.json --resolve-conflicts PRESERVE
    # If vpc-cni is not an EKS add-on yet, use create-addon instead of update-addon.

    # AWS Load Balancer Controller (needs the eks-pod-identity-agent add-on)
    curl.exe -o iam_policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v3.6.3/docs/install/iam_policy.json
    '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"pods.eks.amazonaws.com"},"Action":["sts:AssumeRole","sts:TagSession"]}]}' | Set-Content trust.json -Encoding ascii
    aws iam create-policy --policy-name "$CLUSTER-alb" --policy-document file://iam_policy.json
    aws iam create-role --role-name "$CLUSTER-alb" --assume-role-policy-document file://trust.json
    aws iam attach-role-policy --role-name "$CLUSTER-alb" --policy-arn "arn:aws:iam::${ACCOUNT}:policy/$CLUSTER-alb"
    aws eks create-pod-identity-association --cluster-name $CLUSTER --region $REGION --namespace kube-system --service-account aws-load-balancer-controller --role-arn "arn:aws:iam::${ACCOUNT}:role/$CLUSTER-alb"
    helm repo add eks https://aws.github.io/eks-charts
    helm repo update eks
    helm install aws-load-balancer-controller eks/aws-load-balancer-controller -n kube-system --set clusterName=$CLUSTER --set region=$REGION --set vpcId=$VPC

## B. Deploy
1. Create the namespace and Secret (not through GitHub):

       kubectl apply -f app/01-namespace.yml
       kubectl create secret generic postgres-secret -n musicrepo --from-literal=POSTGRES_USER=music --from-literal=POSTGRES_PASSWORD=YourPassword123

2. Test by hand, one file at a time:

       kubectl apply --dry-run=server -f app/
       kubectl apply -f app/02-resourcequota.yml     # continue 03, 04 ... 11
       kubectl get pods,svc,hpa,pvc,ingress -n musicrepo

3. Run one backup now:

       kubectl create job --from=cronjob/postgres-backup backup-test -n musicrepo
       kubectl logs -n musicrepo job/backup-test

4. Test files (delete after use):

       kubectl apply -f tests/13-probes-test.yml
       kubectl get pod probe-test -n musicrepo -w
       kubectl delete -f tests/

## C. Bundle with Argo CD
Put the `app` folder in GitHub as deploymentfiles/app, delete the old Argo app, edit repoURL, then:

    kubectl apply -f argocd/16-argocd-app.yml

## D. Monitoring
    kubectl create namespace monitoring
    kubectl create secret generic grafana-admin -n monitoring --from-literal=admin-user=admin --from-literal=admin-password=ChooseAStrongOne
    kubectl apply -f app/04-storageclass.yml
    kubectl apply -f argocd/17-monitoring-helm.yml
Press Sync on the "monitoring" app in Argo CD, then:

    kubectl port-forward svc/monitoring-grafana -n monitoring 3001:80

Open http://localhost:3001. You get cluster, node and pod dashboards.

## E. Cleanup (deletes data)
Delete the Argo apps, then the musicrepo and monitoring namespaces, wait for the load
balancer to disappear, then run terraform destroy. Retained EBS volumes, the ALB role
and policy, and the EBS CSI role must be removed by hand.

## Extra files
- app/18-pdb.yml and app/19-rbac-viewer.yml: applied with the app folder.
- monitoring/20-alert-rules.yml: `kubectl apply -f monitoring/20-alert-rules.yml` after monitoring is running.
  Alerts show in Prometheus; sending email or Slack messages needs Alertmanager setup.
- optional/21-ingress-https.yml: replaces 09 (copy it over that file) once you have a domain and certificate.
