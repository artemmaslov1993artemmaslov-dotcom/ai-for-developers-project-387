ALTER TABLE bookings
  ADD COLUMN guest_topic varchar(200);

ALTER TABLE bookings
  ADD CONSTRAINT bookings_guest_topic_check
  CHECK (
    guest_topic IS NULL
    OR (guest_topic = btrim(guest_topic) AND char_length(guest_topic) BETWEEN 1 AND 200)
  );
