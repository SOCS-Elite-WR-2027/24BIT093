-- Skillora Community Skill Directory — MySQL Schema

CREATE DATABASE IF NOT EXISTS skillora
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE skillora;

CREATE TABLE IF NOT EXISTS residents (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  zone VARCHAR(80) NOT NULL,
  unit_or_street VARCHAR(120) DEFAULT '',
  contact_info VARCHAR(160) NOT NULL,
  bio TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_resident_name_zone (name, zone)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS skills (
  id INT AUTO_INCREMENT PRIMARY KEY,
  resident_id INT NOT NULL,
  title VARCHAR(140) NOT NULL,
  category ENUM(
    'Home Repair',
    'Tutoring',
    'Health & Care',
    'Tech Support',
    'Gardening',
    'Cooking',
    'Crafts',
    'Transport',
    'Other'
  ) NOT NULL DEFAULT 'Other',
  proficiency ENUM('Beginner', 'Intermediate', 'Experienced', 'Certified') NOT NULL DEFAULT 'Intermediate',
  description TEXT NOT NULL,
  availability VARCHAR(160) NOT NULL,
  tags VARCHAR(255) DEFAULT '',
  status ENUM('verified', 'pending', 'flagged', 'archived') NOT NULL DEFAULT 'pending',
  is_available TINYINT(1) NOT NULL DEFAULT 1,
  admin_note TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_skills_category (category),
  INDEX idx_skills_status (status),
  INDEX idx_skills_available (is_available),
  CONSTRAINT fk_skills_resident
    FOREIGN KEY (resident_id) REFERENCES residents(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS community_needs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(160) NOT NULL,
  category ENUM(
    'Home Repair',
    'Tutoring',
    'Health & Care',
    'Tech Support',
    'Gardening',
    'Cooking',
    'Crafts',
    'Transport',
    'Other'
  ) NOT NULL DEFAULT 'Other',
  requested_by VARCHAR(120) NOT NULL,
  zone VARCHAR(80) NOT NULL,
  description TEXT NOT NULL,
  urgency ENUM('Low', 'Medium', 'High') NOT NULL DEFAULT 'Medium',
  status ENUM('open', 'matched', 'resolved') NOT NULL DEFAULT 'open',
  matched_skill_id INT NULL,
  follow_up_note TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_needs_status (status),
  CONSTRAINT fk_needs_skill
    FOREIGN KEY (matched_skill_id) REFERENCES skills(id)
    ON DELETE SET NULL
) ENGINE=InnoDB;
