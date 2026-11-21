{%- from "kubernetes/distro/k3s/map.jinja" import k3s with context %}

# rename? move to jinja?

# this is the only place to find options to configure https://github.dev/k3s-io/k3s
# navigate to pkg/daemons/config/types.go
# https://docs.k3s.io/cli/server
k3s_config:
  file.managed:
    - name: {{ k3s.distro_config.installer_file }}
    - contents: {{ k3s.distro_config.installer_config|yaml_encode }}
    - makedirs: True
    - replace: True
    - user: {{ k3s.user }}
    - group: {{ k3s.group|default(k3s.user) }}
    - require:
      - service: docker
{%- for kubelet_config_name,contents in k3s.distro_config.kubelet_configs.items() %}
k3s_kubelet_config_{{ kubelet_config_name }}:
  file.managed:
    - name: {{ k3s.distro_config.kubelet_confd ~ kubelet_config_name }}
    - contents: {{ contents|yaml_encode }}
    - makedirs: True
    - replace: True
    - user: {{k3s.user}}
    - group: {{k3s.group|default(k3s.user)}}
    - require:
        - file: k3s_config
{%- endfor %}
{%- for path,contents in k3s.distro_config.extra_files.items() %}
k3s_extra_file_{{ path }}:
  file.managed:
    - name: {{ path }}
    - contents: {{ contents|yaml_encode }}
    - makedirs: True
    - replace: True
    - user: {{k3s.user}}
    - group: {{k3s.group|default(k3s.user)}}
    - require:
        - file: k3s_config
{%- endfor %}
k3s_registry_mirror:
  file.managed:
    - name: {{ k3s.distro_config.registries_file }}
    - contents: {{ k3s.distro_config.registries|yaml_encode }}
    - makedirs: True
    - replace: True
    - user: {{ k3s.user }}
    - group: {{ k3s.group|default(k3s.user) }}
    - require:
        - file: k3s_config
