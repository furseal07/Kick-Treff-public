package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;

public class MatchRecordAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");

        // 로그인 체크
        if (user_num == null) {
            return "redirect:/users/loginUserForm.do";
        }

        // 폼에서 값 받기
        long match_num = Long.parseLong(request.getParameter("match_num"));
        int home_score = Integer.parseInt(request.getParameter("home_score"));
        int away_score = Integer.parseInt(request.getParameter("away_score"));

        // 점수 음수 방지
        if (home_score < 0 || away_score < 0) {
            return "redirect:/ref/match/recordForm.do?match_num=" + match_num;
        }
        String userNums[] = request.getParameterValues("user_num");
	    String goals[] = request.getParameterValues("goal");
	    String assists[] = request.getParameterValues("assist");
	    String yellowCards[] = request.getParameterValues("yellow_cards");
	    String redCards[] = request.getParameterValues("red_cards");
	    		
	    MatchDAO dao = MatchDAO.getInstance();
	    dao.savePlayerRecords(match_num, userNums, goals, assists, yellowCards, redCards);


        // 경기 결과 저장
        dao.insertMatchResult(match_num, home_score, away_score, user_num);
        
        // 선수 기록 저장 후 개인 점수 반영
        dao.applyUserTierScoreByMatch(match_num);
        
        request.setAttribute("notice_msg", "경기 기입 완료되었습니다.");
        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);
        // 저장 후 상세 페이지로 이동
        return "common/alert_view.jsp";
	}

}
