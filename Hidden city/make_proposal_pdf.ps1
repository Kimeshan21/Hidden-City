$ErrorActionPreference = 'Stop'
$proposal = @'
Hidden City Project Proposal
3. Analysis Phase
Project: Hidden City - Your city like you've never seen it before
Date: 9 October 2026
Baseline: GitHub branch ui/map, commit 195e8c0
Repository: https://github.com/Kimeshan21/Hidden-City/tree/ui/map

3.1 Introduction
Hidden City is a mobile application designed to help people discover lesser-known places and activities within their city. Discoveries may include local food spots, markets, parks, wildlife sightings, recreational activities, and other places of interest.

The proposed system brings location information, community contributions, and content moderation into one application. Users will discover places through an interactive map, search for relevant information, and filter discoveries by category. Community submissions will follow an approval process before becoming visible to other users.

The project uses Flutter and Dart for the application, Supabase for authentication and database services, and OpenStreetMap through flutter_map for map display. The ui/map branch provides registration, login, map interaction, location permission handling, search, category filtering, and retrieval of approved discoveries. Submission and moderation workflows are represented in the database design and form part of the proposed expansion.

The analysis phase identifies user needs, evaluates the existing approach, examines data integrity, and defines requirements for completing the system.

Sources: repository README.md; hidden_city/lib/main.dart.

3.2 Information Gathering Methodology
Information gathering will combine observation, participatory activities, and interviews. Repository review provides technical evidence about the current application. Proposed research will establish whether its features meet users' needs.

Observation
The team will observe how residents and visitors find unfamiliar places using maps, social media, online searches, and recommendations. Attention will be given to the time required to find a place, assess its relevance, locate it, and determine whether its information is current.

Participants will also be observed using the prototype. Tasks will include registering, locating a discovery, applying a category filter, searching for a place, and opening its details. The team will record task completion, navigation difficulties, errors, and requests for assistance.

Participatory methodology
Potential users will participate in practical prototype sessions. Participants should include residents, visitors, students, and people familiar with local attractions or businesses. Participants will suggest useful categories, discuss information needed before visiting a place, and give feedback on the map and discovery details. Their involvement will refine the interface and prioritise submissions, saved places, and reporting inaccurate information.

Interviews
Semi-structured interviews will address the following questions:
- How do users currently discover unfamiliar places?
- What information makes a recommendation trustworthy?
- Which details are essential before visiting a location?
- Would users share discoveries and photographs?
- What concerns do users have about location privacy?
- How should incorrect or inappropriate submissions be handled?

Responses will be grouped into usability, trust, privacy, and information accuracy themes. These themes will become requirements and will be checked against prototype feedback.

These activities are planned research. The repository does not contain interview transcripts, observation records, or completed participant studies. This proposal does not present invented research results.

3.3 Analysis of the Existing System
The existing discovery approach consists of separate sources such as social media posts, general map searches, online listings, and personal recommendations. This is the problem context to be investigated through the proposed research.

A user may hear about a place through one source, search for its location through another, and consult separate posts to establish whether it is still available. The study will examine how frequently this fragmented process creates difficulty.

The existing Hidden City prototype addresses part of this process. Its map screen retrieves records from the Supabase approved_discoveries view and displays them as markers. Users can search titles, descriptions, categories, and location names. Category filters narrow the displayed discoveries. Selecting a marker opens a panel containing information about the place.

The map initially centres on Durban. When location services and permission are available, it can centre on the user's position. Otherwise, it retains the default position. Registration and login use Supabase authentication.

The prototype establishes the discovery and authentication foundation. Source review does not establish that every backend configuration or device scenario has been tested.

Sources: hidden_city/lib/screens/explore_map_screen.dart; hidden_city/lib/screens/login_screen.dart.

3.4 Data Analysis: Data Integrity and Constraints
Hidden City requires structured data about users, places, categories, photographs, interactions, and reports. Supabase PostgreSQL provides the relational database foundation.

Existing database integrity controls:
- Record identification: primary keys identify records; several tables use UUIDs.
- User profiles: profile IDs reference authenticated users. Usernames are unique when supplied.
- Categories: category names are required and unique.
- Coordinates: latitude must be between -90 and 90; longitude between -180 and 180.
- Discovery content: titles require 3-120 characters; descriptions require 3-5,000 characters.
- Moderation: status is restricted to pending, approved, or rejected.
- Images: images reference posts; display order cannot be negative.
- Interactions: each user-post-interaction combination is unique, preventing duplicate likes or saves of the same type.
- Reports: reasons require 3-1,000 characters and reference existing posts and profiles.

Foreign keys preserve relationships. Deletion rules remove dependent records or clear optional references, depending on the relationship. Timestamps record creation, modification, moderation, and confirmation information.

The completed system should also validate submitted content, file types, file sizes, and location accuracy. Valid coordinates alone do not prove that a discovery exists. The last_confirmed_at timestamp does not establish that a person independently verified the place.

Database rules must protect administrative roles and moderation fields from unauthorised changes. These controls require testing against the deployed database.

Source: schema.sql.

3.5 Weaknesses of the Current System
The proposed research will investigate these potential weaknesses in the existing discovery approach:
- Information may be scattered across unrelated sources.
- Recommendations may omit precise locations or useful descriptions.
- Old posts may remain visible after circumstances change.
- Users may struggle to distinguish reliable information from inaccurate submissions.
- Discovery categories and descriptions may be inconsistent.

The repository also identifies areas requiring further development:

Incomplete community workflows: the database supports posts, images, interactions, and reports, but the active application does not provide complete screens for submissions, moderation, likes, saves, or reporting.

Connectivity dependence: authentication, database retrieval, and map tiles rely on external services. A complete offline discovery experience is not implemented.

Retrieval scalability: the discovery repository retrieves approved records without pagination or geographic distance filtering. Larger datasets will need more selective queries.

Security rules: the profile update policy does not explicitly protect the role field. The owner post update policy does not require the updated post to remain pending. These rules should be tightened to preserve administrative authority and moderation.

Image visibility: the schema defines a public image bucket. The system must decide whether photographs associated with unapproved submissions should remain private until approval.

Deployment consistency: the SQL file contains inconsistent dollar quoting in the set_updated_at function definition. This should be corrected before deploying that script afresh.

These are repository development and deployment findings; they do not contradict the reported operation of the current app.

Sources: hidden_city/lib/repositories/discovery_repository.dart; schema.sql.

3.6 Analysis of the Proposed System: Functional Requirements
The system will serve registered users and administrators.

FR1 - Registration: users shall register with an email, password, and display name, with an optional username. Status: implemented.

FR2 - Authentication: users shall log in, and the application shall respond to authentication state changes. Status: implemented through Supabase authentication and the authentication gate.

FR3 - Map discovery: users shall browse approved discoveries on an interactive map. Status: implemented.

FR4 - Search: users shall search titles, descriptions, categories, or location names. Status: implemented.

FR5 - Category filtering: users shall filter discoveries by category. Status: implemented.

FR6 - Location: the application shall request location permission and support recentering. Status: implemented, with a default location when GPS is unavailable.

FR7 - Discovery details: users shall open a discovery's details from its marker. Status: implemented.

FR8 - Submission: users shall submit a title, description, category, and coordinates. Status: database support exists; interface proposed.

FR9 - Photographs: users shall attach photographs to discoveries. Status: database and storage support exist; interface proposed.

FR10 - Moderation: administrators shall approve or reject pending submissions and record moderation details. Status: database support exists; interface proposed.

FR11 - Interactions: users shall like and save discoveries. Status: database support exists; interface proposed.

FR12 - Reporting: users shall report inaccurate or inappropriate content; administrators shall resolve reports. Status: database support exists; interface proposed.

FR13 - Profile and sign-out: users shall manage permitted profile details and sign out. Status: profile data and sign-out service exist; user controls require completion.

Intended workflow: Submit discovery -> Pending review -> Administrator decision -> Approved discovery appears on the map.

Rejected submissions must remain outside the public discovery listing. Enforcement must occur in the database and interface.

Sources: hidden_city/lib/services/auth_service.dart; schema.sql; application screens.

3.7 Non-Functional Requirements
These are proposed quality requirements and acceptance targets, rather than claims about measured performance.

Usability: at least 80% of pilot participants should find and open a relevant discovery without assistance.

Performance: retrieval and display of an initial test dataset of 100 approved discoveries should complete within five seconds on the agreed test device and connection.

Security: unauthenticated requests and ordinary user accounts must fail tests for unauthorised administrative operations.

Privacy: location permission must be requested explicitly. Precise user location must not be added to profile records merely for map recentering.

Reliability: network failures and denied location permission must produce controlled behaviour without an application crash.

Accessibility: essential controls must remain usable with enlarged text and screen readers. Meaning must not depend only on colour.

Maintainability: screens, services, models, and repositories should remain separated, with automated checks for critical behaviour.

Compatibility: agreed target platforms must pass build and device checks, including authentication, maps, and permissions.

Scalability: discovery retrieval should support pagination or geographic filtering as the dataset grows.

Data recovery: a backup and restoration procedure must be documented and verified before production use.

The reviewed branch contains global error handling and logging, but its logger passes raw errors and stack traces to the logging library. Sensitive-data redaction and an explicit production logging policy remain requirements for that repository baseline.

Sources: hidden_city/lib/services/logger_service.dart; hidden_city/lib/errors/error_handler.dart.

3.8 Data Modeling for the Proposed System
The model separates authentication, user profiles, discoveries, categories, photographs, interactions, and reports.

Authentication user: user ID and authentication information managed by Supabase Auth. Each account has one application profile.

Profile: ID, username, display name, avatar URL, role, and timestamps. A profile can create posts, interactions, and reports.

Category: ID, name, description, and icon name. A category can classify many posts; a post may have an optional category.

Post: ID, author ID, title, description, coordinates, location details, status, moderation fields, and timestamps. A post belongs to one author and can have multiple images, interactions, and reports.

Post image: ID, post ID, storage path, and display order. Each image belongs to one post.

Interaction: ID, user ID, post ID, interaction type, and creation time. Connects a user to a post through a like or save.

Report: ID, reporter ID, post ID, reason, and resolution fields. Connects a reporter to a post requiring review.

Relationships:
- Authentication user to profile: one-to-one.
- Profile to authored posts: one-to-many.
- Category to posts: one-to-many, with an optional category on each post.
- Post to images, interactions, and reports: one-to-many.
- Profile to interactions and submitted reports: one-to-many.
- Administrator profiles may also be referenced as moderators and report resolvers.

The approved_discoveries view combines approved posts with category and author information. It is a derived view, not a separate table. The Flutter Discovery model converts its result into objects used by the map. View access must be verified alongside the underlying row-level security policies.

The structure reduces repeated information: categories are maintained centrally, photographs are related records, and likes, saves, and reports are recorded independently. It supports expansion of the discovery prototype into a moderated community application.

Sources: schema.sql; hidden_city/lib/models/discovery.dart.

Repository References
All source paths above refer to commit 195e8c010a4edd5e2aeaf223db05577f4233b271 on branch ui/map.
View source files at:
https://github.com/Kimeshan21/Hidden-City/tree/195e8c010a4edd5e2aeaf223db05577f4233b271

Basis of assessment: source-code and schema review, not verification of the deployed database. Local edits made after this commit are outside this proposal's repository baseline.
'@

$outputPath = Join-Path $PSScriptRoot 'Hidden_City_Analysis_Proposal.pdf'
$pages = [Collections.Generic.List[string]]::new()
$lines = [Collections.Generic.List[object]]::new()
foreach ($paragraph in ($proposal -split "`r?`n")) {
  $heading = $paragraph -match '^3\.[1-8] ' -or $paragraph -in @('Hidden City Project Proposal','3. Analysis Phase','Repository References')
  if ($paragraph.Length -eq 0) { $lines.Add(@{text='';heading=$false}); continue }
  $width = if ($heading) { 68 } else { 91 }
  $remaining = $paragraph
  while ($remaining.Length -gt $width) {
    $cut = $remaining.LastIndexOf(' ', $width)
    if ($cut -lt 1) { $cut = $width }
    $lines.Add(@{text=$remaining.Substring(0,$cut);heading=$heading})
    $remaining = $remaining.Substring($cut).TrimStart()
  }
  $lines.Add(@{text=$remaining;heading=$heading})
}
$pageContent = [Text.StringBuilder]::new()
$y = 780
$pageNumber = 1
function Escape-PdfText([string]$s) { return $s.Replace('\','\\').Replace('(','\(').Replace(')','\)') }
function Finish-Page {
  $footer = Escape-PdfText "Hidden City | Analysis Phase | 9 October 2026                         Page $pageNumber"
  [void]$pageContent.Append("BT /F1 8 Tf 48 28 Td ($footer) Tj ET`n")
  $pages.Add($pageContent.ToString())
}
foreach ($line in $lines) {
  $height = if ($line.heading) { 23 } else { 14 }
  if ($y -lt 65 -or ($line.heading -and $y -lt 105)) {
    Finish-Page
    $pageNumber++
    $pageContent = [Text.StringBuilder]::new()
    $y = 780
  }
  if ($line.text) {
    $font = if ($line.heading) { '/F2 13' } else { '/F1 10' }
    $escaped = Escape-PdfText $line.text
    [void]$pageContent.Append("BT $font Tf 48 $y Td ($escaped) Tj ET`n")
  }
  $y -= $height
}
Finish-Page
$objects = [Collections.Generic.List[string]]::new()
$objects.Add('<< /Type /Catalog /Pages 2 0 R >>')
$kids = for ($i=0; $i -lt $pages.Count; $i++) { "$(5 + 2*$i) 0 R" }
$objects.Add("<< /Type /Pages /Count $($pages.Count) /Kids [$($kids -join ' ')] >>")
$objects.Add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>')
$objects.Add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>')
for ($i=0; $i -lt $pages.Count; $i++) {
  $streamId = 6 + 2*$i
  $objects.Add("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents $streamId 0 R >>")
  $content = $pages[$i]
  $objects.Add("<< /Length $([Text.Encoding]::ASCII.GetByteCount($content)) >>`nstream`n$content" + "endstream")
}
$pdf = [Text.StringBuilder]::new("%PDF-1.4`n")
$offsets = [Collections.Generic.List[int]]::new()
for ($i=0; $i -lt $objects.Count; $i++) {
  $offsets.Add([Text.Encoding]::ASCII.GetByteCount($pdf.ToString()))
  [void]$pdf.Append("$($i+1) 0 obj`n$($objects[$i])`nendobj`n")
}
$xref = [Text.Encoding]::ASCII.GetByteCount($pdf.ToString())
[void]$pdf.Append("xref`n0 $($objects.Count+1)`n0000000000 65535 f `n")
foreach ($offset in $offsets) { [void]$pdf.Append($offset.ToString('0000000000') + " 00000 n `n") }
[void]$pdf.Append("trailer`n<< /Size $($objects.Count+1) /Root 1 0 R >>`nstartxref`n$xref`n%%EOF`n")
[IO.File]::WriteAllBytes($outputPath, [Text.Encoding]::ASCII.GetBytes($pdf.ToString()))
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'Hidden_City_Analysis_Proposal.txt'), $proposal)
Write-Output "Created $outputPath ($($pages.Count) pages, $((Get-Item -LiteralPath $outputPath).Length) bytes)"
