import models.io.upbound.dev.meta.v1alpha1 as metav1alpha1

_releases = [
    {name = "kube-prometheus-stack", version = "92.18.0", namespace = "monitoring"}
    {name = "metrics-server", version = "3.14.0", namespace = "kube-system"}
]

items = [
    metav1alpha1.CompositionTest {
        metadata.name = "observe-prometheus-and-metrics-server"
        spec = {
            compositionPath = "apis/observestacks/composition.yaml"
            xrdPath = "apis/observestacks/definition.yaml"
            xrPath = "examples/observestacks/prometheus-and-metrics.yaml"
            timeoutSeconds = 60
            validate = False
            observedResources = [{
                apiVersion = "helm.m.crossplane.io/v1beta1"
                kind = "Release"
                metadata = {
                    name = release.name
                    namespace = "default"
                    annotations = {"crossplane.io/composition-resource-name" = release.name}
                }
                status.conditions = [{type = "Ready", status = "True"}]
            } for release in _releases]
            assertResources = [{
                apiVersion = "aws.hops.ops.com.ai/v1alpha1"
                kind = "ObserveStack"
                metadata.name = "observe"
                status.ready = True
            }] + [{
                apiVersion = "helm.m.crossplane.io/v1beta1"
                kind = "Release"
                metadata.name = release.name
                spec = {
                    managementPolicies = ["Observe"]
                    forProvider = {
                        chart.version = release.version
                        namespace = release.namespace
                        maxHistory = 20
                    }
                }
            } for release in _releases]
        }
    }
]
