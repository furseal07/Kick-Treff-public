package kr.notice.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.cs.dao.NoticeDAO;
import kr.cs.vo.NoticeVO;

public class NoticeDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        int notice_num = parseInt(request.getParameter("notice_num"), 0);

        if (notice_num == 0) {
            notice_num = parseInt(request.getParameter("noticeNum"), 0);
        }

        if (notice_num <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 공지사항 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/notice/list.do");
            return "common/alert.jsp";
        }

        NoticeDAO dao = NoticeDAO.getInstance();

        dao.updateNoticeViewCount(notice_num);

        NoticeVO notice = dao.getNotice(notice_num);

        if (notice == null) {
            request.setAttribute("alertMsg", "공지사항을 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/notice/list.do");
            return "common/alert.jsp";
        }

        NoticeVO prevNotice = dao.getPrevNotice(notice_num);
        NoticeVO nextNotice = dao.getNextNotice(notice_num);
        List<NoticeVO> recentNotices = dao.getRecentNoticeList(5);

        request.setAttribute("notice", notice);
        request.setAttribute("noticeViewCount", notice.getView_count());
        request.setAttribute("prevNotice", prevNotice);
        request.setAttribute("nextNotice", nextNotice);
        request.setAttribute("recentNotices", recentNotices);

        return "common/notice/noticeDetail.jsp";
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (Exception e) {
            return defaultValue;
        }
    }
}