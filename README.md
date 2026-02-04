# crossplane-composition-generator-libsonnet

This library wraps a namespace scoped managed resource in a composition. This library is superseding [crossplane-namespaced-libsonnet].

The [crossplane-namespaced-libsonnet] library had the goal of providing a namespace scoped resource for the cluster scoped managed resources (Crossplane v1 only provided that). Now that Crossplane v2 has landed and most providers have namespace scoped managed resources, this library will not be as useful.

However, the pattern of wrapping a managed resource into a Composition provides a way to run additional functions on the resource in a pipeline before it hits the control plane. For example, it can be used to do conformity checks or apply security best-practices.

[crossplane-namespaced-libsonnet]: https://github.com/Duologic/crossplane-namespaced-libsonnet

## Usage

```jsonnet
local composed = import 'github.com/Duologic/crossplane-composition-generator-libsonnet/main.libsonnet';

local crds = std.parseYaml(importstr './crds.yaml');
local namespacedCRDs = std.filter(function(crd) crd.spec.scope == 'Namespaced', crds);

composed.fromCRD(namespacedCRDs[0])
```

This returns a `Composition` and `CompositeResourceDefinition` for this CRD:

```json
{
   "composition": {
      "apiVersion": "apiextensions.crossplane.io/v1",
      "kind": "Composition",
      "metadata": {
         "annotations": {
            "tanka.dev/namespaced": "false"
         },
         "labels": {
            "crossplane.io/xrd": "alertenrichmentv1beta1s.alerting.grafana.composed"
         },
         "name": "alertenrichmentv1beta1-composed"
      },
      "spec": {
         "compositeTypeRef": {
            "apiVersion": "alerting.grafana.composed/v1alpha1",
            "kind": "AlertenrichmentV1Beta1"
         },
         "mode": "Pipeline",
         "pipeline": [
            {
               "functionRef": {
                  "name": "function-patch-and-transform"
               },
               "input": {
                  "apiVersion": "pt.fn.crossplane.io/v1beta1",
                  "kind": "Resources",
                  "resources": [
                     {
                        "base": {
                           "apiVersion": "alerting.grafana.m.crossplane.io/v1alpha1",
                           "kind": "AlertenrichmentV1Beta1"
                        },
                        "name": "alertenrichmentv1beta1",
                        "patches": [...]
                     }
                  ]
               },
               "step": "patch-and-transform"
            }
         ]
      }
   },
   "definition": {
      "apiVersion": "apiextensions.crossplane.io/v1",
      "kind": "CompositeResourceDefinition",
      "metadata": {
         "annotations": {
            "tanka.dev/namespaced": "false"
         },
         "name": "alertenrichmentv1beta1s.alerting.grafana.composed"
      },
      "spec": {
         "defaultCompositionRef": {
            "name": "alertenrichmentv1beta1-composed"
         },
         "group": "alerting.grafana.composed",
         "names": {
            "kind": "AlertenrichmentV1Beta1",
            "plural": "alertenrichmentv1beta1s"
         },
         "scope": "Namespaced",
         "versions": [...]
      }
   }
}
```
