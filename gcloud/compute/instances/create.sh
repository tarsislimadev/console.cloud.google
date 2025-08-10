. .env

echo "INSTANCE_NAME: ${INSTANCE_NAME}"
echo "PROJECT: ${PROJECT}"
echo "REGION: ${REGION}"
echo "ZONE: ${ZONE}"
echo "MACHINE_TYPE: ${MACHINE_TYPE}"
echo "SCHEDULE_NAME: ${SCHEDULE_NAME}"

sleep 2

gcloud compute instances create ${INSTANCE_NAME} \
  --project=${PROJECT} \
  --zone=${ZONE} \
  --machine-type=${MACHINE_TYPE} \
  --network-interface=network-tier=PREMIUM,stack-type=IPV4_ONLY,subnet=default \
  --metadata=enable-osconfig=TRUE \
  --no-restart-on-failure \
  --maintenance-policy=TERMINATE \
  --provisioning-model=SPOT \
  --instance-termination-action=STOP \
  --service-account=default \
  --scopes=https://www.googleapis.com/auth/devstorage.read_only,https://www.googleapis.com/auth/logging.write,https://www.googleapis.com/auth/monitoring.write,https://www.googleapis.com/auth/service.management.readonly,https://www.googleapis.com/auth/servicecontrol,https://www.googleapis.com/auth/trace.append \
  --create-disk=auto-delete=yes,boot=yes,device-name=${INSTANCE_NAME},image=projects/debian-cloud/global/images/debian-12-bookworm-v20250709,mode=rw,size=10,type=pd-balanced \
  --no-shielded-secure-boot \
  --no-shielded-vtpm \
  --no-shielded-integrity-monitoring \
  --labels=goog-ops-agent-policy=v2-x86-template-1-4-0,goog-ec-src=vm_add-gcloud \
  --reservation-affinity=none

printf 'agentsRule:\n  packageState: installed\n  version: latest\ninstanceFilter:\n  inclusionLabels:\n  - labels:\n      goog-ops-agent-policy: v2-x86-template-1-4-0\n' > config.yaml

gcloud compute instances ops-agents policies create goog-ops-agent-v2-x86-template-1-4-0-${ZONE} \
  --project=${PROJECT} \
  --zone=${ZONE} \
  --file=config.yaml

gcloud compute resource-policies create snapshot-schedule ${SCHEDULE_NAME} \
  --project=${PROJECT} \
  --region=${REGION} \
  --max-retention-days=14 \
  --on-source-disk-delete=keep-auto-snapshots \
  --daily-schedule \
  --start-time=04:00

gcloud compute disks add-resource-policies ${INSTANCE_NAME} \
  --project=${PROJECT} \
  --zone=${ZONE} \
  --resource-policies=projects/${PROJECT}/regions/${REGION}/resourcePolicies/${SCHEDULE_NAME}
