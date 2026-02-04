local crds = std.parseYaml(importstr './crds.yaml');
local composed = import './main.libsonnet';

local namespacedCRDs = std.filter(function(crd) crd.spec.scope == 'Namespaced', crds);

//composed.fromCRD(crds[0])
composed.fromCRD(namespacedCRDs[0])
