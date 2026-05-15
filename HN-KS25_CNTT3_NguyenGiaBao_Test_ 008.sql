
-- TẠO VÀ SỬ DỤNG CƠ SỞ DỮ LIỆU
CREATE DATABASE IF NOT EXISTS football_management;
USE football_management;

-- PHẦN 1: DDL – THIẾT KẾ CSDL 

-- 1. Tạo bảng TEAMS 
CREATE TABLE teams (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    founded_year YEAR NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    ranking_position INT DEFAULT 0,
    CONSTRAINT chk_founded_year CHECK (founded_year <= YEAR(CURDATE()))
);

-- 2. Tạo bảng COACHES
CREATE TABLE coaches (
    coach_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    experience_years INT DEFAULT 0,
    team_id INT,
    CONSTRAINT fk_coaches_teams FOREIGN KEY (team_id) REFERENCES teams(team_id) ON DELETE SET NULL
);

-- 3. Tạo bảng PLAYERS 
CREATE TABLE players (
    player_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    jersey_number INT NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    CONSTRAINT fk_players_teams FOREIGN KEY (team_id) REFERENCES teams(team_id) ON DELETE SET NULL
);

-- 4. Tạo bảng MATCHES
CREATE TABLE matches (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    home_team_id INT,
    away_team_id INT,
    match_date DATETIME NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    match_status VARCHAR(30) DEFAULT 'Scheduled',
    CONSTRAINT fk_matches_home FOREIGN KEY (home_team_id) REFERENCES teams(team_id) ON DELETE SET NULL,
    CONSTRAINT fk_matches_away FOREIGN KEY (away_team_id) REFERENCES teams(team_id) ON DELETE SET NULL
);

-- 5. Tạo bảng PLAYER_STATISTICS 
CREATE TABLE player_statistics (
    stat_id INT AUTO_INCREMENT PRIMARY KEY,
    player_id INT,
    match_id INT,
    goals INT DEFAULT 0,
    assists INT DEFAULT 0,
    yellow_cards INT DEFAULT 0,
    rating_score DECIMAL(3,1) DEFAULT 0,
    CONSTRAINT fk_stats_players FOREIGN KEY (player_id) REFERENCES players(player_id) ON DELETE CASCADE,
    CONSTRAINT fk_stats_matches FOREIGN KEY (match_id) REFERENCES matches(match_id) ON DELETE CASCADE
);


-- PHẦN 2: DML – INSERT, UPDATE, DELETE 
-- --- Câu 1 – INSERT ---

INSERT INTO teams (team_id, team_name, founded_year, stadium, ranking_position) VALUES
(1, 'Manchester City', 1880, 'Etihad Stadium', 1),
(2, 'Real Madrid', 1902, 'Santiago Bernabeu', 2),
(3, 'Hanoi FC', 2006, 'Hang Day Stadium', 3),
(4, 'Saigon United', 2015, 'Thong Nhat Stadium', 5),
(5, 'Thép xanh Nam Định', 1979, 'Thiên Trường Stadium', 10);

INSERT INTO coaches (coach_id, full_name, nationality, experience_years, team_id) VALUES
(1, 'Pep Guardiola', 'Spanish', 15, 1),
(2, 'Carlo Ancelotti', 'Italian', 25, 2),
(3, 'Chu Đình Nghiêm', 'Vietnamese', 12, 3),
(4, 'Alexandre Polking', 'German-Brazilian', 10, 4),
(5, 'Park Hang-seo', 'Korean', 30, 5);

INSERT INTO players (player_id, full_name, jersey_number, position, salary, team_id) VALUES
(1, 'Erling Haaland', 9, 'Forward', 45000000.00, 1),
(2, 'Kevin De Bruyne', 17, 'Midfielder', 40000000.00, 1),
(3, 'Nguyễn Quang Hải', 19, 'Midfielder', 60000000.00, 3),
(4, 'Kylian Mbappe', 7, 'Forward', 50000000.00, 2),
(5, 'Nguyễn Văn Quyết', 10, 'Forward', 55000000.00, 3);


INSERT INTO matches (match_id, home_team_id, away_team_id, match_date, stadium, match_status) VALUES
(1, 1, 2, '2026-05-10 19:00:00', 'Etihad Stadium', 'Finished'),
(2, 3, 4, '2026-05-12 18:30:00', 'Hang Day Stadium', 'Finished'),
(3, 5, 1, '2026-05-15 20:00:00', 'Thien Truong Stadium', 'Scheduled'),
(4, 2, 3, '2026-05-20 21:00:00', 'Santiago Bernabeu', 'Scheduled'),
(5, 4, 5, '2026-05-25 17:00:00', 'Thong Nhat Stadium', 'Scheduled');

INSERT INTO player_statistics (stat_id, player_id, match_id, goals, assists, yellow_cards, rating_score) VALUES
(1, 1, 1, 2, 1, 0, 9.5),
(2, 4, 1, 1, 0, 1, 8.2),
(3, 3, 2, 0, 2, 0, 8.5),
(4, 5, 2, 3, 0, 0, 9.0),
(5, 1, 4, 0, 0, 3, 5.0);

-- --- Câu 2 – UPDATE & DELETE ---
-- Tăng 15% lương cho các cầu thủ Forward có rating_score trung bình > 8.0
UPDATE players 
SET salary = salary * 1.15
WHERE position = 'Forward' 
  AND player_id IN (
      SELECT player_id 
      FROM player_statistics 
      GROUP BY player_id 
      HAVING AVG(rating_score) > 8.0
  );

-- Xóa các bản ghi trong player_statistics có số thẻ vàng lớn hơn 2
DELETE FROM player_statistics 
WHERE yellow_cards > 2;


-- PHẦN 3: TRUY VẤN CƠ BẢN 


-- Câu 1: Cầu thủ có lương > 50.000.000 hoặc chơi ở vị trí Midfielder
SELECT full_name, jersey_number, position 
FROM players
WHERE salary > 50000000 OR position = 'Midfielder';

-- Câu 2: Đội bóng thứ hạng từ 1 đến 5 và sân vận động bắt đầu bằng chữ "S"
SELECT team_name, stadium 
FROM teams
WHERE ranking_position BETWEEN 1 AND 5 
  AND stadium LIKE 'S%';

-- Câu 3: Trận đấu sắp xếp theo ngày mới nhất, hiển thị 3 trận ở trang thứ hai (Bỏ qua 3 trận đầu)
SELECT match_id, stadium, match_date 
FROM matches
ORDER BY match_date DESC
LIMIT 3 OFFSET 3;


-- PHẦN 4: TRUY VẤN NÂNG CAO
-- Câu 1: Liệt kê họ tên, tên đội, tổng bàn thắng, tổng kiến tạo của cầu thủ
SELECT p.full_name AS player_name, t.team_name, 
       IFNULL(SUM(ps.goals), 0) AS total_goals, 
       IFNULL(SUM(ps.assists), 0) AS total_assists
FROM players p
LEFT JOIN teams t ON p.team_id = t.team_id
LEFT JOIN player_statistics ps ON p.player_id = ps.player_id
GROUP BY p.player_id, p.full_name, t.team_name;

-- Câu 2: Đội bóng có tổng số bàn thắng của các cầu thủ > 10
SELECT t.team_name, SUM(ps.goals) AS total_team_goals
FROM teams t
JOIN players p ON t.team_id = p.team_id
JOIN player_statistics ps ON p.player_id = ps.player_id
GROUP BY t.team_id, t.team_name
HAVING SUM(ps.goals) > 10;

-- Câu 3: Cầu thủ có mức lương cao nhất hệ thống
SELECT player_id, full_name, salary 
FROM players
WHERE salary = (SELECT MAX(salary) FROM players);


-- PHẦN 5: INDEX & VIEW 

-- Câu 1: Tạo chỉ mục (Composite Index) phục vụ tối ưu truy vấn theo position và salary
CREATE INDEX idx_position_salary ON players(position, salary);

-- Câu 2: Tạo view hiển thị thông tin quỹ lương đội bóng (không tính cầu thủ lương = 0)
CREATE OR REPLACE VIEW view_team_salary_stats AS
SELECT t.team_name, 
       COUNT(p.player_id) AS total_players, 
       SUM(p.salary) AS total_salary_fund
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id AND p.salary > 0
GROUP BY t.team_id, t.team_name;



-- PHẦN 6: TRIGGER 
-- Câu 1: Tự động tăng lương thêm 5% khi thêm thống kê có goals > 10
DELIMITER $$
CREATE TRIGGER trg_after_insert_stats
AFTER INSERT ON player_statistics
FOR EACH ROW
BEGIN
    IF NEW.goals > 10 THEN
        UPDATE players 
        SET salary = salary * 1.05
        WHERE player_id = NEW.player_id;
    END IF;
END$$
DELIMITER ;
