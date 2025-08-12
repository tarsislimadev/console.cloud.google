. .env

sleep 2

gcloud compute instances create ${GCLOUD_INSTANCE} \
 --project=${GCLOUD_PROJECT} \
 --zone=${GCLOUD_ZONE} \
 --machine-type=${GCLOUD_MACHINE} \
 --network-interface=network-tier=PREMIUM,stack-type=IPV4_ONLY,subnet=default \
 --metadata=enable-osconfig=TRUE \
 --no-restart-on-failure \
 --maintenance-policy=TERMINATE \
 --provisioning-model=SPOT \
 --instance-termination-action=STOP \
 --service-account=default \
 --scopes=https://www.googleapis.com/auth/devstorage.read_only,https://www.googleapis.com/auth/logging.write,https://www.googleapis.com/auth/monitoring.write,https://www.googleapis.com/auth/service.management.readonly,https://www.googleapis.com/auth/servicecontrol,https://www.googleapis.com/auth/trace.append \
 --create-disk=auto-delete=yes,boot=yes,device-name=${GCLOUD_INSTANCE},image=projects/debian-cloud/global/images/debian-12-bookworm-v20250709,mode=rw,size=10,type=pd-balanced \
 --no-shielded-secure-boot \
 --no-shielded-vtpm \
 --no-shielded-integrity-monitoring \
 --labels=goog-ops-agent-policy=v2-x86-template-1-4-0,goog-ec-src=vm_add-gcloud \
 --reservation-affinity=none

printf 'agentsRule:\n packageState: installed\n version: latest\ninstanceFilter:\n inclusionLabels:\n - labels:\n goog-ops-agent-policy: v2-x86-template-1-4-0\n' > config.yaml

gcloud compute instances ops-agents policies create goog-ops-agent-v2-x86-template-1-4-0-${GCLOUD_ZONE} \
 --project=${GCLOUD_PROJECT} \
 --zone=${GCLOUD_ZONE} \
 --file=config.yaml

gcloud compute resource-policies create snapshot-schedule ${GCLOUD_SCHEDULE} \
 --project=${GCLOUD_PROJECT} \
 --region=${GCLOUD_REGION} \
 --max-retention-days=14 \
 --on-source-disk-delete=keep-auto-snapshots \
 --daily-schedule \
 --start-time=04:00

gcloud compute disks add-resource-policies ${GCLOUD_INSTANCE} \
 --project=${GCLOUD_PROJECT} \
 --zone=${GCLOUD_ZONE} \
 --resource-policies=projects/${GCLOUD_PROJECT}/regions/${GCLOUD_REGION}/resourcePolicies/${GCLOUD_SCHEDULE}

gcloud compute firewall-rules create allow-https \
 --network=default \
 --action=ALLOW \
 --rules=tcp:443 \
 --source-ranges=0.0.0.0/0 \
 --target-tags="${GCLOUD_TAG_NAME}"

gcloud compute instances add-tags "${GCLOUD_INSTANCE}" \
 --tags=${GCLOUD_TAG_NAME} \
 --zone=${GCLOUD_ZONE}
