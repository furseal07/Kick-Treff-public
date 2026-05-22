package kr.vote.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.vote.dao.VoteDAO;

public class MomVoteAction implements Action {

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		 HttpSession session = request.getSession();
	     Long user_num = (Long) session.getAttribute("user_num");

	     if (user_num == null) {
	    	 return "redirect:/users/loginForm.do";
	     }

        long match_num = Long.parseLong(request.getParameter("match_num"));
        long target_user_num = Long.parseLong(request.getParameter("target_user_num"));

        VoteDAO dao = VoteDAO.getInstance();
        dao.insertMomVote(match_num, user_num, target_user_num);

        request.setAttribute("notice_msg", "MOM 투표가 완료되었습니다.");
        request.setAttribute("notice_url",
                request.getContextPath() + "/com/match/detail.do?match_num=" + match_num);

        return "common/alert_view.jsp";
	}

}
