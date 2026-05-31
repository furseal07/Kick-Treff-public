package kr.match.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.match.vo.MatchAttendanceVO;
import kr.match.vo.MatchDetailVO;
import kr.match.vo.MatchPlayerRecordVO;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubMembersVO;
import kr.vote.dao.VoteDAO;
import kr.vote.vo.MatchVoteVO;

public class MatchDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");
        
        if (user_num == null) {
            request.setAttribute("notice_msg", "로그인 후 경기 상세정보를 확인할 수 있습니다.");
            request.setAttribute("notice_url", request.getContextPath() + "/users/loginUserForm.do");
            return "common/alert_view.jsp";
        }

        long match_num = Long.parseLong(request.getParameter("match_num"));
        

        MatchDAO dao = MatchDAO.getInstance();
        ClubDAO clubDAO = ClubDAO.getInstance();
        
        boolean hasApplied = false;
        Integer role = null;
        Long club_num = null;
        
        Integer myClubTier = null;
        boolean canApplyByTier = false;

        // 로그인한 사용자의 클럽/역할/신청 여부 조회
        if (user_num != null) {
            ClubMembersVO member = clubDAO.getMyClubNum(user_num);

            if (member != null) {
                role = member.getRole();
                club_num = member.getClub_num();

                if (club_num != null) {
                    hasApplied = dao.hasMatchApplication(match_num, club_num);
                }
            }
        }

        // 매치 상세 조회
        MatchDetailVO detail = dao.getMatchDetail(match_num);

        if (detail == null) {
            request.setAttribute("notice_msg", "존재하지 않는 경기입니다.");
            request.setAttribute("notice_url", request.getContextPath() + "/com/match/list.do");
            return "common/alert_view.jsp";
        }
        
        if(club_num != null) {
        	int clubTier = clubDAO.getClubTier(club_num);
        	myClubTier = clubTier;
        	
        	canApplyByTier = clubTier<= detail.getTier();
        }

        Long home_num = detail.getHome_num();
        Long away_num = detail.getAway_num();

        // 참가자 목록 조회
        List<MatchAttendanceVO> homeList = null;
        List<MatchAttendanceVO> awayList = null;

        if (home_num != null) {
            homeList = dao.getAttendanceList(match_num, home_num);
        }

        if (away_num != null) {
            awayList = dao.getAttendanceList(match_num, away_num);
        }

        // 선수 개인 기록 조회
        List<MatchPlayerRecordVO> playerRecordList =
                dao.getMatchPlayerRecordResultList(match_num);

        boolean hasPlayerRecord =
                playerRecordList != null && !playerRecordList.isEmpty();

        // 경기 시간이 지났는지 여부
        boolean matchTimePassed = dao.isMatchTimePassed(
                detail.getRes_date(),
                detail.getRes_time()
        );

        

        
        
        VoteDAO voteDAO = VoteDAO.getInstance();

        boolean isParticipant = false;
        boolean hasMomVoted = false;
        boolean hasMannerVoted = false;

        List<MatchVoteVO> momVoteTargetList = null;
        List<MatchVoteVO> mannerVoteTargetList = null;
        List<MatchVoteVO> momVoteResultList = null;
        List<MatchVoteVO> mannerVoteResultList = null;

        momVoteResultList = voteDAO.getMomVoteResultList(match_num);
        mannerVoteResultList = voteDAO.getMannerVoteResultList(match_num);

        if (user_num != null && detail.getStatus() == 3) {
            isParticipant = voteDAO.isMatchParticipant(match_num, user_num);

            if (isParticipant) {
                hasMomVoted = voteDAO.hasMomVoted(match_num, user_num);
                hasMannerVoted = voteDAO.hasMannerVoted(match_num, user_num);

                if (!hasMomVoted) {
                    momVoteTargetList = voteDAO.getMomVoteTargetList(match_num, user_num);
                }

                if (!hasMannerVoted) {
                    mannerVoteTargetList = voteDAO.getMannerVoteTargetList(match_num, user_num);
                }
            }
        }
        
     // MOM / 득점왕 / 도움왕 계산
     String momName = null;
     String goalKingName = null;
     String assistKingName = null;

     int momVoteCount = 0;
     int maxGoal = 0;
     int maxAssist = 0;
        
     // MOM은 투표 결과 1등 기준
     if (momVoteResultList != null && !momVoteResultList.isEmpty()) {
        MatchVoteVO momWinner = momVoteResultList.get(0);
        momName = momWinner.getName();
        momVoteCount = momWinner.getVote_count();
        }

        // 득점왕 / 도움왕은 선수 개인 기록 기준
        if (hasPlayerRecord) {
            for (MatchPlayerRecordVO record : playerRecordList) {

                int goal = record.getGoal();
                int assist = record.getAssist();

                if (goal > maxGoal) {
                    maxGoal = goal;
                    goalKingName = record.getName();
                }

                if (assist > maxAssist) {
                    maxAssist = assist;
                    assistKingName = record.getName();
                }
            }
        }
        
        
        request.setAttribute("isParticipant", isParticipant);
        request.setAttribute("hasMomVoted", hasMomVoted);
        request.setAttribute("hasMannerVoted", hasMannerVoted);

        request.setAttribute("momVoteTargetList", momVoteTargetList);
        request.setAttribute("mannerVoteTargetList", mannerVoteTargetList);

        request.setAttribute("momVoteResultList", momVoteResultList);
        request.setAttribute("mannerVoteResultList", mannerVoteResultList);

        request.setAttribute("hasApplied", hasApplied);
        request.setAttribute("club_num", club_num);
        request.setAttribute("role", role);
        
        request.setAttribute("myClubTier", myClubTier);
        request.setAttribute("canApplyByTier", canApplyByTier);

        request.setAttribute("detail", detail);
        request.setAttribute("homeList", homeList);
        request.setAttribute("awayList", awayList);

        request.setAttribute("playerRecordList", playerRecordList);
        request.setAttribute("hasPlayerRecord", hasPlayerRecord);
        request.setAttribute("matchTimePassed", matchTimePassed);

        request.setAttribute("momName", momName);
        request.setAttribute("goalKingName", goalKingName);
        request.setAttribute("assistKingName", assistKingName);

        request.setAttribute("momVoteCount", momVoteCount);
        request.setAttribute("maxGoal", maxGoal);
        request.setAttribute("maxAssist", maxAssist);

        return "match/matchDetail.jsp";
    }
}