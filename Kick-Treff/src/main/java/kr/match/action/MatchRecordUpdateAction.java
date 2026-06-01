package kr.match.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.users.dao.UsersDAO;

public class MatchRecordUpdateAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");

        if (user_num == null) {
            return "redirect:/users/loginForm.do";
        }

        long match_num = Long.parseLong(request.getParameter("match_num"));
        int home_score = Integer.parseInt(request.getParameter("home_score"));
        int away_score = Integer.parseInt(request.getParameter("away_score"));

        if (home_score < 0 || away_score < 0) {
            return "redirect:/ref/recordUpdateForm.do?match_num=" + match_num;
        }

        String[] userNums = request.getParameterValues("user_num");
        String[] goals = request.getParameterValues("goal");
        String[] assists = request.getParameterValues("assist");
        String[] yellowCards = request.getParameterValues("yellow_cards");
        String[] redCards = request.getParameterValues("red_cards");

        MatchDAO dao = MatchDAO.getInstance();
        
        if (!dao.hasMatchResult(match_num)) {
            request.setAttribute("notice_msg", "수정할 경기 결과가 없습니다. 먼저 경기 결과를 작성해주세요.");
            request.setAttribute("notice_url", request.getContextPath() + "/ref/recordForm.do?match_num=" + match_num);
            return "common/alert_view.jsp";
        }

        dao.updateFullMatchRecord(
                match_num,
                home_score,
                away_score,
                user_num,
                userNums,
                goals,
                assists,
                yellowCards,
                redCards
        );

        request.setAttribute("notice_msg", "경기 기록이 수정되었습니다.");
        request.setAttribute("notice_url", request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);

        return "common/alert_view.jsp";
	}

}
