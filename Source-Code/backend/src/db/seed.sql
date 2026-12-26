-- Skillora — Sample Neighbourhood Seed Data

USE skillora;

INSERT IGNORE INTO residents (id, name, zone, unit_or_street, contact_info, bio) VALUES
  (1, 'Ananya Rao', 'Block A — Maple Court', 'Apt 204', 'ananya.rao@localmail.test | +91 98401 11220', 'Electrical engineer who enjoys fixing small appliances and mentoring students.'),
  (2, 'Karthik Menon', 'Block B — Cedar Lane', 'House 12', 'karthik.m@localmail.test | +91 98402 33445', 'Weekend carpenter and plumbing helper for the neighbourhood.'),
  (3, 'Meera Nair', 'Block C — Banyan Park', 'Apt 108', 'meera.nair@localmail.test | +91 98403 55661', 'Former high-school math teacher offering evening tutoring and exam prep.'),
  (4, 'Rohan Verma', 'Block A — Maple Court', 'Apt 310', 'rohan.v@localmail.test | +91 98404 77882', 'Full-stack developer happy to help seniors with phones, Wi-Fi, and laptops.'),
  (5, 'Priya Sundaram', 'Block D — Lakeview', 'House 07', 'priya.s@localmail.test | +91 98405 99003', 'Urban gardener specializing in balcony herbs, composting, and soil care.'),
  (6, 'David Thomas', 'Block B — Cedar Lane', 'Apt 402', 'david.t@localmail.test | +91 98406 12340', 'Certified first-aid volunteer and retired nurse.'),
  (7, 'Lakshmi Iyer', 'Block C — Banyan Park', 'House 19', 'lakshmi.i@localmail.test | +91 98407 45671', 'Home baker and South Indian cooking host for community potlucks.'),
  (8, 'Arjun Krishnan', 'Block D — Lakeview', 'Apt 115', 'arjun.k@localmail.test | +91 98408 88992', 'Owns a hatchback and helps with airport drops and urgent errands.');

INSERT IGNORE INTO skills (id, resident_id, title, category, proficiency, description, availability, tags, status, is_available, admin_note) VALUES
  (1, 2, 'Plumbing & Leak Repair', 'Home Repair', 'Experienced', 'Fixes dripping faucets, blocked sinks, flush tanks, and basic pipe fittings.', 'Sat–Sun, 9:00 AM – 1:00 PM', 'plumbing,faucet,pipes,sink', 'verified', 1, 'Verified by community committee.'),
  (2, 1, 'Small Appliance & Fan Repair', 'Home Repair', 'Certified', 'Diagnoses table fans, mixers, irons, and switches safely with spare parts guidance.', 'Weekdays, 6:30 PM – 8:30 PM', 'electrical,fan,appliance,wiring', 'verified', 1, 'Certified technician.'),
  (3, 3, 'Mathematics & Science Tutoring', 'Tutoring', 'Certified', 'One-on-one and small group tutoring for grades 6–12 in algebra, geometry, and physics.', 'Mon–Fri, 5:00 PM – 7:30 PM', 'math,physics,exam prep,students', 'verified', 1, 'Confirmed credentials with Block C coordinator.'),
  (4, 4, 'Wi-Fi, Laptop & Phone Setup', 'Tech Support', 'Experienced', 'Sets up home routers, backs up photos, removes malware, and guides seniors on smartphones.', 'Evenings after 7:00 PM & Sundays', 'wifi,laptop,smartphone,seniors', 'verified', 1, ''),
  (5, 5, 'Balcony Garden & Composting', 'Gardening', 'Experienced', 'Helps set up drip watering, organic kitchen compost bins, and pest-free herb planters.', 'Sat mornings, 7:30 AM – 10:30 AM', 'plants,compost,balcony,herbs', 'verified', 1, ''),
  (6, 6, 'Basic First Aid & BP Checks', 'Health & Care', 'Certified', 'Routine blood pressure checks, wound care guidance, and emergency CPR awareness sessions.', 'Daily on call, 8:00 AM – 8:00 PM', 'first aid,blood pressure,seniors,cpr', 'verified', 1, 'First-aid certificate on file.'),
  (7, 7, 'Traditional Baking & Meal Prep', 'Cooking', 'Experienced', 'Weekend cooking demos and batch meal prep support for families welcoming newborns or recovering.', 'Sun, 3:00 PM – 6:00 PM', 'baking,cooking,meal prep,potluck', 'pending', 1, 'Awaiting committee confirmation.'),
  (8, 8, 'Carpool & Errand Transport', 'Transport', 'Intermediate', 'Shared rides to the metro station, hospital checkups, and monthly grocery runs.', 'Tue & Thu mornings; weekends flexible', 'carpool,metro,hospital,groceries', 'pending', 1, ''),
  (9, 1, 'Hand Soldering & DIY Kits', 'Crafts', 'Intermediate', 'Teaches simple electronics kits and repairs loose charging cables or toy circuits.', 'Sundays by request', 'soldering,diy,electronics,repair', 'verified', 0, 'Temporarily paused while travelling.'),
  (10, 4, 'Resume & Interview Coaching', 'Tutoring', 'Experienced', 'Reviews resumes for college graduates and runs mock technical/HR interviews.', 'Sat, 2:00 PM – 5:00 PM', 'resume,career,interview,mentoring', 'flagged', 1, 'Please add preferred meeting location.');

INSERT IGNORE INTO community_needs (id, title, category, requested_by, zone, description, urgency, status, matched_skill_id, follow_up_note) VALUES
  (1, 'Fix leaking kitchen sink in Apt 102', 'Home Repair', 'Kavya Subramanian', 'Block A — Maple Court', 'Under-sink P-trap drips steadily during dishwashing; needs wrench inspection.', 'High', 'matched', 1, 'Karthik agreed to inspect this Saturday at 10 AM.'),
  (2, 'Router setup for retired couple', 'Tech Support', 'Suresh Babu', 'Block B — Cedar Lane', 'New dual-band router needs Wi-Fi password configured and smart TV reconnected.', 'Medium', 'open', NULL, 'Waiting for volunteer availability.'),
  (3, 'Weekly algebra revision before finals', 'Tutoring', 'Divya Ramesh', 'Block C — Banyan Park', 'Looking for 2 sessions a week for a grade 9 student covering linear equations.', 'Medium', 'matched', 3, 'Trial session scheduled for Wednesday 5 PM.'),
  (4, 'Community compost bin kickoff', 'Gardening', 'Residents Association', 'Block D — Lakeview', 'Need guidance setting up two shared aerobic compost drums near the park.', 'Low', 'resolved', 5, 'Completed workshop with 11 households attending.');
