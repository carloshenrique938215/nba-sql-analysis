-- Jogadores Ativos

WITH tb_player_active AS (

    SELECT  
        person_id,
        team_id,
        display_first_last,
        substr(birthdate,1,10) AS birthdate,
        country,
        last_affiliation,
        position

    FROM common_player_info
    WHERE rosterstatus	= 'Active'
),

-- Quantidade de jogadores Ativos por time

tb_player_active_team AS (

        SELECT  
            team_id,
            count(person_id) AS playerforTeam
        FROM tb_player_active
        GROUP BY team_id
),

-- Ano de criação dos times

tb_year_founded AS (

    SELECT  id,
            full_name,
            substr(CAST(year_founded AS STRING),1,4) AS year_founded
    FROM team
),

-- media, max e min de pontos e quant. de jogos, vitorias e derrotas dos times jogando em casa

tb_partidashome AS (

    SELECT  
        team_id_home,
        COALESCE(count(*), 0) AS partidasHome,
        ROUND(avg(pts_home), 2) AS mediaptsHome,
        max(pts_home) AS maxptsHome,
        min(pts_home) AS minptsHome,
        sum(COALESCE(CASE WHEN wl_home = 'W' THEN 1 ELSE 0
        END, 0)) AS winHome,
        sum(COALESCE(CASE WHEN wl_home = 'L' THEN 1 ELSE 0
        END, 0)) AS loserHome
    FROM game
    GROUP BY team_id_home
    ORDER BY mediaptsHome DESC
),

-- media, max e min de pontos e quant. de jogos, vitorias e derrotas dos times jogando fora de casa

tb_partidasaway AS (

    SELECT  
        team_id_away,
        COALESCE(count(*), 0) AS partidasAway,
        ROUND(avg(pts_away), 2) AS mediaptsAway,
        max(pts_away) AS maxptsAway,
        min(pts_away) AS minptsAway,
        sum(COALESCE(CASE WHEN wl_away = 'W' THEN 1 ELSE 0
        END, 0)) AS winAway,
        sum(COALESCE(CASE WHEN wl_away = 'L' THEN 1 ELSE 0
        END, 0)) AS loserAway
    FROM game
    GROUP BY team_id_away
    ORDER BY mediaptsAway DESC
)

-- Partidas Totais por time e taxa de vitoria por partida

tb_pttotal AS (

    SELECT 
        t1.team_id_home,
        t1.partidasHome,
        t1.winHome,
        t1.loserHome,
        t2.team_id_away,
        COALESCE(t2.partidasAway, 0) AS partidasAway, 
        COALESCE(t2.winAway, 0) AS winAway,
        COALESCE(t2.loserAway, 0) AS loserAway,
        t1.partidasHome + COALESCE(t2.partidasAway, 0) AS partidasTotais,
        t1.winHome + COALESCE(t2.winAway, 0) AS winTotais,
        t1.loserHome + COALESCE(t2.loserAway, 0) AS loserTotais,
        ROUND(1. * (t1.winHome + COALESCE(t2.winAway, 0)) / (t1.partidasHome + COALESCE(t2.partidasAway, 0)), 2) AS win_rate
    FROM tb_partidashome AS t1
    LEFT JOIN tb_partidasaway AS t2
    ON t1.team_id_home = t2.team_id_away
),

tb_join AS (

    SELECT  
        t1.team_id,
        t2.full_name,
        t2.year_founded,
        t1.playerforTeam,
        t3.partidasHome,
        t3.mediaptsHome,
        t3.maxptsHome,
        t3.minptsHome,
        t3.winHome,
        t3.loserHome,
        t4.partidasAway,
        t4.mediaptsAway,
        t4.maxptsAway,
        t4.minptsAway,
        t4.winAway,
        t4.loserAway,
        t5.partidasTotais,
        t5.win_rate

    FROM tb_player_active_team AS t1

    LEFT JOIN tb_year_founded AS t2
    ON t1.team_id =  t2.id

    LEFT JOIN tb_partidashome AS t3
    ON t1.team_id = t3.team_id_home

    LEFT JOIN tb_partidasaway AS t4
    ON t1.team_id = t4.team_id_away

    LEFT JOIN tb_pttotal AS t5
    ON team_id = t5.team_id_home
)

SELECT *
FROM tb_join
