# Hungry Hungry Hippo (H3)

H3 is the self-deposit application for the Stanford Digital Repository (SDR). Stanford users use it to describe their scholarly works, deposit them, and manage the collections they are deposited into. SDR-wide terms follow [DSA's glossary](https://github.com/sul-dlss/dor-services-app/blob/main/GLOSSARY.md); this glossary adds H3's own terms and how H3 uses the shared ones.

## Repository

**SDR**:
The Stanford Digital Repository, which takes in, preserves, and provides access to Stanford's digital content. SDR, not H3, is the system of record for a Work's or Collection's metadata and content.
_Avoid_: DOR, the repository

**Deposit application**:
An application that depositors use to deposit into SDR; H3 is one.

**Cocina**:
SDR's data model for describing objects. A Work's or Collection's Cocina is the authoritative record that H3 reads and writes.
_Avoid_: MODS

**Druid**:
The identifier SDR assigns to every Work and Collection, such as `druid:bc123df4567`.
_Avoid_: ID, object ID

**PURL**:
A Work's or Collection's permanent public address, such as `https://purl.stanford.edu/bc123df4567`.

**PURL page**:
The public landing page found at a PURL.
_Avoid_: PURL (for the page), public webpage

**DOI**:
A persistent identifier registered with DataCite for citing a Work, derived from its druid.

**Roundtripping**:
Converting a Work's or Collection's Cocina into H3's representation and back without loss. Only roundtrippable Works and Collections can be edited in H3.

## Deposited things

**Work**:
H3's name for a Digital Repository Object (DRO): a single scholarly item (its content plus descriptive metadata), always within exactly one Collection.
_Avoid_: Item, deposit (as a noun)

**Article**:
A Work describing a published journal article, started by looking up its DOI.

**GitHub Repository Work**:
A Work that archives a public GitHub repository, deposited automatically for each new GitHub Release.

**GitHub Release**:
A tagged release of a GitHub repository, each of which becomes a new version of its GitHub Repository Work.
_Avoid_: Release (unqualified)

**Collection**:
A group of Works whose Collection Settings govern how Works are deposited into it. Although SDR lets a DRO belong to several collections, an H3 Work belongs to exactly one.

**Collection Settings**:
The rules a Collection Manager sets for the Collection's Works, such as Access, Embargo, License, DOI, and whether Review is required. Many can be delegated to the depositor ("depositor selects").

**Content**:
The files a Work holds and how they are organized, as distinct from its metadata. Collections have no content.
_Avoid_: Attachments

**Globus**:
A transfer service used to upload content too large or numerous for the browser.

**Staging**:
The file system where content deposited through H3 waits before accessioning.

**Work Type**:
The single type best describing a Work's primary nature (e.g., Text, Data, Software), optionally refined by **Work Subtypes**.
_Avoid_: Content type, resource type

**Contributor**:
A person or organization credited with creating a Work, with Roles and Affiliations. Not necessarily an H3 User.
_Avoid_: Author, creator

## People and permissions

**User**:
A Stanford person who signs into H3 with a SUNet ID.

**Depositor**:
Whoever deposits a particular Work or Collection, whatever their role.

**Owner**:
The User who holds a Work (initially its creator) and receives notifications about it. Ownership can be changed.
_Avoid_: User (for this relationship), creator

**Collection Creator**:
A User permitted to create Collections.

**Administrator**:
SDR staff permitted to do anything in H3.
_Avoid_: Admin user, superuser

**Collection Manager**:
A User who edits a Collection's settings and participants and can manage all of its Works.
_Avoid_: Collection owner, collection admin

**Collection Depositor**:
A User permitted to create Works in a Collection and manage their own.
_Avoid_: Depositor (for the role)

**Reviewer**:
A User who approves or returns Works submitted for Review in a Collection.

**Share**:
Access to one Work granted by its Owner to another User, at the level of view, edit, or deposit.
_Avoid_: Collaborator, permission

## Lifecycle

**Deposit**:
Everything a depositor does to get a Work or Collection into SDR through H3: registering it, saving drafts, and closing versions, which starts accessioning.
_Avoid_: Publish, submit

**Version**:
A numbered state of a Work or Collection in SDR. Every change happens in a new version.

**Draft**:
H3's name for an open version: one whose content and metadata can still be changed. A Work or Collection has at most one draft.
_Avoid_: Unsaved changes

**Closed version**:
A version whose content and metadata can no longer be changed. Closing a version (H3's "Deposit" button) starts accessioning.

**Accessioning**:
SDR's processing of a closed version so that it is stored, described, and made available at its PURL.
_Avoid_: Ingest

**Public version**:
A public, citable version number shown on the PURL page. H3 creates a new public version only when a Work's content changes; metadata-only changes update the current public version.
_Avoid_: User version (outside code)

**Version Description**:
The depositor's short note on what changed in a version ("What's changing?"); not shown on the PURL page.

**Discard**:
Throwing away the draft of a previously deposited Work or Collection, returning it to its last closed version.
_Avoid_: Revert

**Purge**:
Deleting a never-deposited Work entirely, which is what discarding its first draft does.
_Avoid_: Delete

**Review**:
An optional Collection step in which a Reviewer approves or returns a Work before its version can be closed.
_Avoid_: Approval workflow, mediated deposit

## Access and rights

**Access**:
Who can see a Work's PURL page and metadata (view) and who can get its content (download). In H3, the PURL page is always public and download is offered to everyone (world) or the Stanford community.
_Avoid_: Visibility

**Embargo**:
A period before a Work's Release Date during which its content cannot be downloaded at its chosen Access.

**Release Date**:
The date an Embargo ends and the Work's content becomes downloadable at its chosen Access.
_Avoid_: Release (unqualified)

**License**:
The open license (or "no license") under which a Work is made available.

**Terms of Use**:
The standard SDR statement shown on every PURL page, plus any custom terms the Collection or depositor adds. SDR calls the custom terms the use and reproduction statement.
_Avoid_: Rights statement

**Terms of Deposit**:
The agreement a User must accept (and periodically re-accept) before depositing.
_Avoid_: Terms of service, deposit agreement
