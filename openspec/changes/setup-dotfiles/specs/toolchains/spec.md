# Spec Delta

## Purpose

Defines which Node, Java and Bun the shell provides, and how a project's version files select Node and Java.

## ADDED Requirements

### Requirement: Default Node, Java and Bun
Outside any project that pins a version, `node` SHALL be the current Node LTS, `java` SHALL be Temurin 25 and `bun` SHALL be the latest Bun, all managed by one version manager.

#### Scenario: Home directory
- **WHEN** the user runs `node --version`, `java -version` and `bun --version` in `~`
- **THEN** Node LTS, Temurin 25 and the latest Bun report their versions

### Requirement: Project versions switch on entry
Changing into a directory with `.nvmrc`, `.node-version`, `.java-version`, `.bun-version` or the version manager's own project file SHALL put the pinned version on PATH, and leaving it SHALL restore the default.

#### Scenario: Project with .nvmrc
- **GIVEN** a project whose `.nvmrc` pins Node 20
- **WHEN** the user changes into it
- **THEN** `node --version` reports Node 20
- **AND** after leaving it, `node --version` reports the default again

#### Scenario: Project with .bun-version
- **GIVEN** a project whose `.bun-version` pins an older Bun
- **WHEN** the user changes into it
- **THEN** `bun --version` reports the pinned version

### Requirement: JAVA_HOME follows the active Java
`JAVA_HOME` SHALL point at the active Java installation.

#### Scenario: Gradle build
- **WHEN** the user runs a tool that reads `JAVA_HOME`
- **THEN** it uses the same Java that `java` runs

### Requirement: One source per runtime
Only one Node, one Java and one Bun SHALL be reachable through PATH at a time (macOS's `/usr/bin/java` launcher aside), all provided by the version manager.

#### Scenario: Which node
- **WHEN** the user runs `which -a node`
- **THEN** exactly one result is listed and it belongs to the version manager
