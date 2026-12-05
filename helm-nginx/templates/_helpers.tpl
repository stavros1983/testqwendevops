{{/*
=============================================================================
_helpers.tpl — библиотека вспомогательных шаблонов (named templates).
Файл НЕ создаёт ресурсов: отсюда другие шаблоны берут именованные блоки
через {{ include "nginx.xxx" . }}. Идёт валидация helm lint, что все ресурсы
остались корректными.
*/}}

{{/*
nginx.name — базовое короткое имя приложения: берём nameOverride из values,
иначе имя чарта ("nginx"); обрезаем до 63 символов (лимит имён в k8s).
*/}}
{{- define "nginx.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
nginx.fullname — полностью квалифицированное имя релиза. Используется как
metadata.name во всех ресурсах, чтобы несколько инсталляций одного чарта
не конфликтовали.
*/}}
{{- define "nginx.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}{{- /* Пользователь задал имя сам — используем как есть. */}}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}{{- /* Базовое имя приложения. */}}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}{{- /* Если имя релиза УЖЕ содержит "nginx" (helm install nginx ./chart) — не дублируем: итог = имя релиза. */}}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}{{- /* Иначе склейка: <release>-nginx. */}}
{{- end }}
{{- end }}
{{- end }}

{{/* nginx.chart — строка "<имячарта>-<версия>" для метки helm.sh/chart (видно, какой версией чарта развернуто). */}}
{{- define "nginx.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
nginx.labels — общий блок меток для ВСЕХ ресурсов. Включает selectorLabels +
версию чарта/приложения + managed-by + пользовательские commonLabels.
*/}}
{{- define "nginx.labels" -}}
helm.sh/chart: {{ include "nginx.chart" . }}{{- /* Версия чарта. */}}
{{ include "nginx.selectorLabels" . }}{{- /* Метки селектора (см. ниже). */}}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}{{- /* Версия NGINX. */}}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}{{- /* Кто управляет: Helm. */}}
{{- with .Values.commonLabels }}{{- /* Дополнительные метки пользователя. */}}
{{ toYaml . }}
{{- end }}
{{- end }}

{{/*
nginx.selectorLabels — МИНИМАЛЬНЫЙ стабильный набор меток. По ним Deployment
находит свои поды, а Service — свои endpoints. ВАЖНО: не должно быть версии
чарта — иначе при upgrade старый ReplicaSet перестал бы находиться селектором.
*/}}
{{- define "nginx.selectorLabels" -}}
app.kubernetes.io/name: {{ include "nginx.name" . }}{{- /* Стандартная рекомендация Kubernetes. */}}
app.kubernetes.io/instance: {{ .Release.Name }}{{- /* Уникальность на инстанс релиза. */}}
{{- end }}

{{/* nginx.serviceAccountName — имя SA: созданный нами (fullname) или указанный пользователем; если create=false и name пуст — "default". */}}
{{- define "nginx.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "nginx.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
nginx.image — полный адрес образа. Учитывает global.imageRegistry (для air-gap
зеркал), repository и tag (tag по умолчанию = Chart.AppVersion).
*/}}
{{- define "nginx.image" -}}
{{- $registry := .Values.global.imageRegistry -}}{{- /* Например registry.example.com. */}}
{{- $repository := .Values.image.repository -}}{{- /* Например nginxinc/nginx-unprivileged. */}}
{{- $tag := .Values.image.tag | default .Chart.AppVersion -}}{{- /* Тег или appVersion. */}}
{{- if $registry }}
{{- printf "%s/%s:%s" $registry $repository $tag }}{{- /* С реестром. */}}
{{- else }}
{{- printf "%s:%s" $repository $tag }}{{- /* Без реестра (Docker Hub). */}}
{{- end }}
{{- end }}
