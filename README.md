

<!-- toc -->

- [Things (old Time Manager)](#things-old-time-manager)
  * [Overview of the projects](#overview-of-the-projects)
  * [GitHub conventions](#github-conventions)
    + [Branches](#branches)
    + [Implementing new features](#implementing-new-features)

<!-- tocstop -->

# Things (old Time Manager)
Let's manage your things so you don't have to.

## Overview of the projects
 - [Flutter App](things/README.md)
 - Firebase
 	- Firestore

## GitHub conventions
### Branches
In order to manage the release status of each update, the repositories have 3 main branches:
- **```main```**: where all features are pushed after implementing them. 

Apart from these branches, additional branches are created branching out from the ```main``` branch to implement any new feature.

### Implementing new features
1. Create a new branch branching out from the ```main``` branch.
1. Make any changes needed in this new branch.
1. Merge the newly created branch into to the ```main``` branch with all the changes.

Once the merge is completed, the changes will become available in the ```main``` branch, which should mean available to the public.