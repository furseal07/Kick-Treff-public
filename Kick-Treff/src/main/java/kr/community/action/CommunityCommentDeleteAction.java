package kr.community.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.controller.Action;

public class CommunityCommentDeleteAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        long userNum = getLoginUserNum(request);

        if (userNum <= 0) {
            return "redirect:/users/loginUserForm.do";
        }

        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return alert(
                    request,
                    "잘못된 요청입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        long boardNum = parseLong(request.getParameter("board_num"));

        if (boardNum <= 0) {
            boardNum = parseLong(request.getParameter("boardNum"));
        }

        long commentNum = parseLong(request.getParameter("comment_num"));

        if (commentNum <= 0) {
            commentNum = parseLong(request.getParameter("commentNum"));
        }

        if (boardNum <= 0 || commentNum <= 0) {
            return alert(
                    request,
                    "잘못된 댓글 접근입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        CommunityDAO dao = CommunityDAO.getInstance();

        int result = dao.deleteComment(commentNum, boardNum, userNum);

        if (result <= 0) {
            return alert(
                    request,
                    "댓글 삭제 권한이 없거나 삭제할 댓글이 없습니다.",
                    request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
            );
        }

        return "redirect:/com/community/detail.do?board_num=" + boardNum;
    }

    private long getLoginUserNum(HttpServletRequest request) {
        Object userNum = request.getSession().getAttribute("user_num");

        if (userNum instanceof Number) {
            return ((Number) userNum).longValue();
        }

        try {
            return Long.parseLong(String.valueOf(userNum));
        } catch (Exception e) {
            return 0;
        }
    }

    private long parseLong(String value) {
        try {
            if (value == null || value.trim().length() == 0) {
                return 0;
            }

            return Long.parseLong(value.trim());
        } catch (Exception e) {
            return 0;
        }
    }

    private String alert(HttpServletRequest request, String message, String url) {
        request.setAttribute("notice_msg", message);
        request.setAttribute("notice_url", url);
        return "common/alert_view.jsp";
    }
}