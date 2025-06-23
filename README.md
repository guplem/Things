<!-- toc -->

- [Things (old Time Manager)](#things-old-time-manager)
  * [Overview of the projects](#overview-of-the-projects)
  * [GitHub conventions](#github-conventions)
    + [Branches](#branches)
    + [Implementing new features](#implementing-new-features)

<!-- tocstop -->

# Things (old Time Manager)
Let's manage your things so you don't have to.

# Architecture
TODO Add more information about the project

# Tips
## File nesting in Android Studio
To make the file structure more readable, you can use the following settings in Android Studio:
1. In the "Project" view, click on the gear icon in the top right corner.
2. Select "File Nesting...".
3. Add the following nesting rules:

| Parent File Suffix | Child File Suffix                                      |
|--------------------|-------------------------------------------------------|
| .dart              | .dart.js; .dart.js.deps; .dart.js.map; .dart.js.tar.gz; .freezed.dart; .g.dart; .module |

> This will group related files together (generated files, etc.) and make the project structure cleaner.