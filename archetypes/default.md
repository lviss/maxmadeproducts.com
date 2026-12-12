{{- $maxID := 0 -}}
{{- range .Site.RegularPages -}}
  {{- with .Params.id -}}
    {{- $n := int . -}}
    {{- if gt $n $maxID -}}
      {{- $maxID = $n -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
+++
date = '{{ .Date }}'
draft = true
title = '{{ replace .File.ContentBaseName "-" " " | title }}'
id = '{{ printf "%05d" (add $maxID 1) }}'
+++
