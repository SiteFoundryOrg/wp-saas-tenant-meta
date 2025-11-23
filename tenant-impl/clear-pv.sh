#!/bin/bash
echo "Clearing PV..."
for pv in $(kubectl get pv | grep Terminating | awk '{print $1}'); do
    echo "Processing PV: $pv"
    kubectl patch pv $pv -p '{"metadata":{"finalizers":null}}'
    kubectl delete pv $pv
done