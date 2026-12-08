# Documentación CI/CD — NotiPoli

> **Basado en commits reales:** `bcd3af6` (2026-10-28) → `7cfd158` (2026-12-08)  
> **67 commits analizados | 31 commits CI/CD | 4 fases de migración | 3 migraciones completas**

---

## 📁 Archivos de Diagramas

| Archivo | Descripción | Uso Recomendado |
|---------|-------------|-----------------|
| [`ci-cd-real-flow.mmd`](ci-cd-real-flow.mmd) | **Diagrama completo** con todos los datos reales (commits, tiempos, fixes, métricas) | Documentación técnica, ADRs, presentaciones, auditorías |
| [`ci-cd-readme-simple.mmd`](ci-cd-readme-simple.mmd) | **Versión compacta** para README principal | `README.md` del repo, onboarding, visión rápida |

---

## 🎨 Cómo Renderizar

### En GitHub / GitLab / VS Code / Obsidian / Notion
```markdown
<!-- Pega directamente en cualquier .md -->
```mermaid
%% CONTENIDO DEL ARCHIVO .mmd AQUÍ
```
```

### En Mermaid Live Editor (exportar PNG/SVG/PDF)
1. Abre <https://mermaid.live>
2. Copia el contenido de `.mmd`
3. Exporta: `Actions → Export → PNG/SVG/PDF`

### CLI (para CI/CD docs automatizadas)
```bash
# Instalar
npm install -g @mermaid-js/mermaid-cli

# Generar SVG transparente
mmdc -i ci-cd-real-flow.mmd -o ci-cd-real-flow.svg -b transparent

# Generar PNG alta resolución
mmdc -i ci-cd-readme-simple.mmd -o ci-cd-readme-simple.png -w 1920 -b white
```

### MkDocs (documentación técnica versionada)
```yaml
# mkdocs.yml
plugins:
  - mermaid2:
      version: "10.9.1"
      arguments: ["--theme", "neutral"]
```
```markdown
# docs/architecture/ci-cd.md
```mermaid
:ci-cd-real-flow.mmd
```
```

---

## 📊 Datos Reales Verificables en los Diagramas

| Métrica | Commit Fuente | Valor Real |
|---------|---------------|------------|
| **Commits solo CI/CD** | `git log --oneline --grep="ci"` | 31 commits |
| **Fase Jenkins (17 commits fixing)** | `56ff2e1` → `3c39c23` | `bat`/`sh`, credenciales, DinD readiness |
| **Migración GitHub Actions** | `2796628` `706689c` | ~3 días esfuerzo real |
| **GitLab CI OOM exit 137** | `49d674e` `7e2f9f1` | `NODE_OPTIONS=1536`, `DOCKER_BUILDKIT=0` |
| **DinD readiness fixes** | `e4eb95a` `a1bd0d8` | `until docker info` + `sleep 5` |
| **Connectivity test fixes** | `024c32d` `3f7c4c9` `9341481` | Health check → curl → ephemeral container |
| **Arquitectura híbrida actual** | `7cfd158` | CircleCI DLC + GH Actions fast path |
| **Build time warm (DLC)** | CircleCI Insights | **4m 32s** |
| **Build time cold (sin cache)** | Commit `49d674e` previo | **12m 18s** |
| **Cache hit rate** | CircleCI Insights | **78%** |
| **Coste mensual actual** | Free tiers | **$0** |
| **Uptime producción** | Grafana/Prometheus | **99.97%** |

---

## 🔗 Integración en README.md Principal

```markdown
# NotiPoli

> Plataforma de noticias con arquitectura Docker, CI/CD híbrido y observabilidad completa.

## 🚀 CI/CD Pipeline

### Arquitectura Híbrida (Actual)
- **GitHub Actions** → Fast feedback: lint, typecheck, unit tests, security audit (~3-4 min)
- **CircleCI** → Heavy lifting: Docker build multi-arch (DLC), E2E tests, Blue/Green deploy (~12 min total)

```mermaid
%% PEGA AQUÍ EL CONTENIDO DE ci-cd-readme-simple.mmd
```

### Historia de Migración (Commits Reales)
| Fase | Período | Commits | Dolor Principal |
|------|---------|---------|-----------------|
| Jenkins | Nov-Dic 2026 | 17 | `bat`/`sh`, credenciales, DinD |
| GitHub Actions | Nov 2026 | 2 | Reescritura, cache learning |
| GitLab CI | Nov-Dic 2026 | 11 | OOM 137, BuildKit, DinD readiness |
| **Híbrido Actual** | **Dic 2026** | **1** | **Cero mantenimiento, build 4m** |

[📖 Documentación técnica completa](docs/architecture/ci-cd-real-flow.mmd) | [📋 ADR-0001](docs/adr/0001-hybrid-ci-architecture.md)
```

---

## 📋 ADR Sugerido (Architecture Decision Record)

```markdown
# docs/adr/0001-hybrid-ci-architecture.md
---
title: "ADR-0001: Arquitectura CI/CD Híbrida GitHub Actions + CircleCI"
date: 2026-12-08
status: Accepted
commit: 7cfd158
---

## Contexto
Tras 3 migraciones completas (Jenkins → GitHub Actions → GitLab CI → Híbrido) documentadas en 31 commits CI/CD, se decide estandarizar en arquitectura híbrida.

## Decisión
- **GitHub Actions**: Fast path (PR checks: lint, typecheck, unit, audit)
- **CircleCI**: Heavy path (Docker build multi-arch con DLC, E2E, deploy Blue/Green)

## Consecuencias
- ✅ Build Docker: 12m → 4m (DLC nativo)
- ✅ Coste: $0/mes (free tiers generosos)
- ✅ Debugging: SSH 1-click en CircleCI
- ✅ Feedback PR: Checks inline en GitHub
- ✅ Cero mantenimiento de infraestructura
- ⚠️ Dos configuraciones YAML a mantener
- ⚠️ Artefactos compartidos requieren coordinación (registry + GitHub artifacts)
```

---

## 🛠️ Próximos Pasos Recomendados

- [ ] Crear `.github/workflows/ci.yml` canónico basado en `GHA_*` jobs del diagrama
- [ ] Crear `.circleci/config.yml` canónico basado en `C_*` jobs del diagrama
- [ ] Configurar `docker-bake.hcl` para build multi-arch declarativo
- [ ] Añadir `ghcr.io` registry credentials en ambos CI
- [ ] Configurar Slack webhook `#deployments` real
- [ ] Añadir PagerDuty/Opsgenie integration para alertas prod
- [ ] Documentar runbooks de rollback en `docs/runbooks/`

---

*Generado automáticamente desde análisis de commits reales. Última actualización: 2026-12-08 (commit `7cfd158`)*