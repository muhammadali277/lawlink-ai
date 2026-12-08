-- =============================================================================
-- LawLink · 07 · Reference data: Pakistan courts (starter set)
-- Superior courts with their principal seats / benches, plus District &
-- Sessions Courts for major cities. Idempotent — extend freely by adding
-- rows in a new migration (or via the dashboard as an admin).
-- =============================================================================
insert into public.pakistan_courts (province, city, area, court_name, court_type) values
  -- Federal
  ('Islamabad Capital Territory', 'Islamabad', null, 'Supreme Court of Pakistan',               'Supreme Court'),
  ('Islamabad Capital Territory', 'Islamabad', null, 'Federal Shariat Court',                   'Federal Shariat Court'),
  ('Islamabad Capital Territory', 'Islamabad', null, 'Islamabad High Court',                    'High Court'),
  ('Islamabad Capital Territory', 'Islamabad', 'East', 'District & Sessions Court Islamabad (East)', 'District Court'),
  ('Islamabad Capital Territory', 'Islamabad', 'West', 'District & Sessions Court Islamabad (West)', 'District Court'),

  -- Punjab
  ('Punjab', 'Lahore',      null, 'Lahore High Court (Principal Seat)',       'High Court'),
  ('Punjab', 'Rawalpindi',  null, 'Lahore High Court, Rawalpindi Bench',      'High Court'),
  ('Punjab', 'Multan',      null, 'Lahore High Court, Multan Bench',          'High Court'),
  ('Punjab', 'Bahawalpur',  null, 'Lahore High Court, Bahawalpur Bench',      'High Court'),
  ('Punjab', 'Lahore',      null, 'District & Sessions Court Lahore',         'District Court'),
  ('Punjab', 'Rawalpindi',  null, 'District & Sessions Court Rawalpindi',     'District Court'),
  ('Punjab', 'Faisalabad',  null, 'District & Sessions Court Faisalabad',     'District Court'),
  ('Punjab', 'Multan',      null, 'District & Sessions Court Multan',         'District Court'),
  ('Punjab', 'Gujranwala',  null, 'District & Sessions Court Gujranwala',     'District Court'),
  ('Punjab', 'Sialkot',     null, 'District & Sessions Court Sialkot',        'District Court'),
  ('Punjab', 'Sargodha',    null, 'District & Sessions Court Sargodha',       'District Court'),
  ('Punjab', 'Bahawalpur',  null, 'District & Sessions Court Bahawalpur',     'District Court'),

  -- Sindh
  ('Sindh', 'Karachi',    null, 'Sindh High Court (Principal Seat)',          'High Court'),
  ('Sindh', 'Hyderabad',  null, 'Sindh High Court, Hyderabad Bench',          'High Court'),
  ('Sindh', 'Sukkur',     null, 'Sindh High Court, Sukkur Bench',             'High Court'),
  ('Sindh', 'Larkana',    null, 'Sindh High Court, Larkana Bench',            'High Court'),
  ('Sindh', 'Karachi',    'South',   'District & Sessions Court Karachi South',   'District Court'),
  ('Sindh', 'Karachi',    'East',    'District & Sessions Court Karachi East',    'District Court'),
  ('Sindh', 'Karachi',    'West',    'District & Sessions Court Karachi West',    'District Court'),
  ('Sindh', 'Karachi',    'Central', 'District & Sessions Court Karachi Central', 'District Court'),
  ('Sindh', 'Karachi',    'Malir',   'District & Sessions Court Karachi Malir',   'District Court'),
  ('Sindh', 'Hyderabad',  null, 'District & Sessions Court Hyderabad',        'District Court'),
  ('Sindh', 'Sukkur',     null, 'District & Sessions Court Sukkur',           'District Court'),
  ('Sindh', 'Larkana',    null, 'District & Sessions Court Larkana',          'District Court'),

  -- Khyber Pakhtunkhwa
  ('Khyber Pakhtunkhwa', 'Peshawar',          null, 'Peshawar High Court (Principal Seat)',      'High Court'),
  ('Khyber Pakhtunkhwa', 'Abbottabad',        null, 'Peshawar High Court, Abbottabad Bench',     'High Court'),
  ('Khyber Pakhtunkhwa', 'Mingora',           null, 'Peshawar High Court, Mingora Bench',        'High Court'),
  ('Khyber Pakhtunkhwa', 'Dera Ismail Khan',  null, 'Peshawar High Court, D.I. Khan Bench',      'High Court'),
  ('Khyber Pakhtunkhwa', 'Bannu',             null, 'Peshawar High Court, Bannu Bench',          'High Court'),
  ('Khyber Pakhtunkhwa', 'Peshawar',          null, 'District & Sessions Court Peshawar',        'District Court'),
  ('Khyber Pakhtunkhwa', 'Mardan',            null, 'District & Sessions Court Mardan',          'District Court'),
  ('Khyber Pakhtunkhwa', 'Abbottabad',        null, 'District & Sessions Court Abbottabad',      'District Court'),
  ('Khyber Pakhtunkhwa', 'Mingora',           null, 'District & Sessions Court Swat',            'District Court'),

  -- Balochistan
  ('Balochistan', 'Quetta', null, 'Balochistan High Court (Principal Seat)',  'High Court'),
  ('Balochistan', 'Sibi',   null, 'Balochistan High Court, Sibi Bench',       'High Court'),
  ('Balochistan', 'Turbat', null, 'Balochistan High Court, Turbat Bench',     'High Court'),
  ('Balochistan', 'Quetta', null, 'District & Sessions Court Quetta',         'District Court'),

  -- Gilgit-Baltistan & AJK
  ('Gilgit-Baltistan',       'Gilgit',       null, 'Gilgit-Baltistan Chief Court',          'High Court'),
  ('Azad Jammu & Kashmir',   'Muzaffarabad', null, 'High Court of Azad Jammu & Kashmir',    'High Court')
on conflict (province, city, court_name) do nothing;
