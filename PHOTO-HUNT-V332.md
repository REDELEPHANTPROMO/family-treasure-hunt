# Photo Hunt v3.32
- Separate Treasure Race, Photo Swap and classic Round by Round entry points. Swap players can add existing bank photos (including folder selections) or take new ones, then explicitly confirm Ready. Changing photos resets readiness.
- Device-local photo folders extend the existing saved-collection records without changing IndexedDB photo data. Create, rename, delete, copy/move membership, select photos from different folders. Deleting a folder does not delete photos.
- New server-authoritative age decks: 4–6, 7–9, 10–12, 13–15, 16+, mixed family; existing standard difficulty remains selectable. Youngest group defaults to untimed, retry questions, no point deductions and no speed bonuses; larger answers and read-aloud if browser supports speech. Some youngest prompts have emoji visual cues; not a complete illustrated quiz bank.
- Photo Hunt avatars use static cached nodes; unchanged markup is not replaced during polling. Physical phone flicker needs confirmation.
- Existing active rooms keep their settings; classic mode retains its original scoring. No paid services or DB migration.
