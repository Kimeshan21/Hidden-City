# Hidden City — Community Safety, Security & User Verification Policy

**Status:** Proposed baseline for the post-validation branch  
**Owner:** Hidden City project administrators  
**Applies to:** All account holders, contributors, moderators and administrators  
**Review:** Before each release and after any serious safety or security incident

This is an operational policy draft, not legal advice. Before a public launch, adapt it to the intended audience and obtain appropriate privacy/legal review, including POPIA obligations where applicable in South Africa.

## 1. Safety principles

1. Protect people first; popularity and engagement never override safety.
2. Collect the minimum personal information needed to operate the service.
3. Treat email verification as proof of control of an inbox, not proof of a person's real-world identity, age, honesty or safety.
4. Do not publish a community post until an authorized administrator approves it.
5. Do not treat automated map data or a user's checkbox as proof that a route is safe.
6. Give users a clear way to report unsafe content and abusive accounts.
7. Apply the same rules consistently and record moderation actions.

## 2. Acceptable use

Users must not submit or distribute threats, harassment, stalking, bullying, hate or targeted abuse; private or identifying information about another person without a lawful basis and permission; images that violate another person's privacy or rights; instructions or promotion of trespassing, breaking into property, bypassing security, evading authorities, or entering restricted areas; dangerous challenges, unsafe routes, misleading access claims, or encouragement to enter construction sites, railway lines, highways, abandoned buildings or other hazardous areas; fraud, impersonation, spam, malicious links, illegal trade or content that infringes intellectual property; false locations, fabricated reviews, manipulated coordinates or content intended to endanger another person.

Do not publish a person's home address, real-time whereabouts, private contact details, or other sensitive location information. Public venue information should be limited to information appropriate for public discovery.

## 3. Location and pedestrian-access policy

Every proposed place must identify the real-world place and give a useful street, area, public entrance or nearby landmark in its description; use the location detector where available and provide accurate coordinates; be reachable through a clear, lawful pedestrian route, without trespassing or crossing prohibited or hazardous areas; avoid revealing private residences, sensitive facilities, restricted sites or locations that create a foreseeable safety risk; and include accurate caveats where opening hours, access restrictions or conditions may change.

Automated geocoding and mapped footways are screening signals only. They do not verify current conditions, lighting, accessibility, opening hours, permission to enter or legal access. Administrators must independently review these factors before approval. When access cannot reasonably be established, reject or request clarification rather than assuming the place is safe.

## 4. User verification and trust levels

### Level 0 — Registered
- Email/password account created.
- May browse features allowed by the current access policy.
- Cannot publish or interact until email verification is complete.

### Level 1 — Email verified
- User has confirmed control of the registered email inbox through Supabase Auth.
- May submit posts and use approved contribution features, subject to rate limits and moderation.
- This is not identity verification and does not imply trustworthiness.

### Level 2 — Additional verification (future, optional)
Consider verified phone number only if a demonstrated abuse problem justifies the extra personal-data collection. Explain the purpose, retention and visibility before collecting it. Never display a phone number publicly. Government ID, facial recognition, biometrics and home-address collection are out of scope for the initial release. Do not introduce them without a documented necessity, proportionality assessment, secure provider, retention/deletion plan and privacy/legal review.

### Administrator accounts
- Must be granted manually by an existing authorized administrator through a trusted administrative process.
- Must use unique credentials and multifactor authentication where supported.
- Must never be granted through public signup, editable client metadata or a user-controlled profile field.
- Must be reviewed periodically and removed promptly when access is no longer needed.

## 5. Content moderation

1. New posts enter pending.
2. Pending and rejected posts must not appear in public feed or map results.
3. An administrator reviews the description, detected address, coordinates, image, access evidence and policy compliance.
4. Approval must be a deliberate administrator action; the author cannot approve their own post.
5. Rejections should include a concise reason where safe and appropriate.
6. Moderators must not use their role to target users or disclose reports unnecessarily.
7. Keep an audit record of moderator, timestamp, decision and reason. Do not place passwords, tokens or unnecessary personal data in logs.

## 6. Reporting, blocking and response

- Provide reporting for unsafe posts, suspicious locations, impersonation, harassment and account abuse.
- Ask for a category and a short explanation; avoid collecting unnecessary sensitive information.
- Restrict reports to the reporter and authorized moderators.
- Blocking should prevent unwanted account-to-account interaction and hide blocked accounts' content from the blocker wherever product features support it. Blocking is not a substitute for reporting imminent threats.
- Review credible threats, doxxing, unsafe access claims and exposed private information urgently.
- Preserve only relevant evidence with restricted access; do not publicly identify reporters.
- Take proportionate action: remove content, reject or unpublish a post, warn or restrict an account, suspend an account, or escalate where appropriate.
- Provide a way to appeal moderation mistakes, except where doing so would create a safety risk.

## 7. Security and privacy controls

- Enforce authorization using Supabase Row Level Security (RLS) and database constraints/triggers; UI checks alone are not security controls.
- Keep the Supabase service-role key, database credentials and other secrets out of Flutter, GitHub and logs. Use only the publishable key in the client.
- Restrict storage uploads by authenticated user, folder, MIME type and size; do not trust file extensions alone.
- Validate and rate-limit sign-up, post creation, reports and other abuse-prone actions. Add server-side rate limiting before public launch.
- Use least privilege for moderators and administrators. Do not let moderators change roles or access unrelated private data.
- Protect account recovery and require strong unique passwords; enable available email verification, CAPTCHA/abuse protection and administrator MFA.
- Minimize precise location retention. Explain why location permission is requested; do not track users continuously. Never publish a submitter's live GPS trail.
- Define retention and deletion processes for accounts, reports, logs and uploaded media. Backups and legal obligations need explicit treatment.
- Maintain dependency updates, security reviews, incident response and tested backups.

## 8. Enforcement and appeals

Policy violations may result in content rejection/removal, temporary posting restrictions, account suspension or permanent ban. Actions should be based on severity, evidence, repetition and immediate risk. Users may appeal through the published support channel. Serious safety issues may be actioned before an appeal is heard.

## 9. Release checklist

- [ ] Email confirmation is enabled in Supabase Auth and verified-email checks are tested.
- [ ] RLS is enabled and reviewed for every exposed table and storage bucket.
- [ ] A normal user cannot change their role, account status, moderation fields or another user's records.
- [ ] Pending/rejected content is inaccessible through feed, map, direct queries and image URLs where appropriate.
- [ ] Reports and blocks have restricted access and a moderation workflow.
- [ ] Rate limits and abuse controls are in place.
- [ ] Admin accounts have MFA and least-privilege access.
- [ ] Privacy notice, terms, retention and deletion procedures are ready.
- [ ] Security tests cover anonymous access, cross-user access, role escalation, self-approval and suspended accounts.
- [ ] Emergency contact and incident-response ownership are documented.
