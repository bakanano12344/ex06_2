package org.zerock.controller;

import java.util.List;
import java.util.UUID;
import javax.servlet.http.HttpSession;
import org.springframework.http.ResponseEntity;
import org.springframework.web.util.WebUtils;
import org.zerock.domain.QuizVO;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication; // ★ 이거 없어서 에러 났을 수 있음
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.zerock.domain.ScoreVO;
import org.zerock.service.WordService;

import lombok.Setter;
import lombok.extern.log4j.Log4j;

@Controller
@Log4j
@RequestMapping("/word/*")
public class WordController {

	@Setter(onMethod_ = @Autowired)
	private WordService service;

	// 1. 학습 화면
	@GetMapping("/study")
	public void study(@RequestParam("level") int level, @RequestParam("day") int day, Model model) {
		log.info("단어 학습 진입: Level " + level + ", Day " + day);
		
		model.addAttribute("words", service.getWordList(level, day));
		model.addAttribute("currentLevel", level);
		model.addAttribute("currentDay", day);
	}
	
	// 2. 퀴즈 화면
    private static final String ACTIVE = WordController.class.getName() + ".attempt";

    private static class Attempt implements java.io.Serializable {
        final String id = UUID.randomUUID().toString();
        final String user;
        final int level, day;
        final int[] keys, sizes;

        Attempt(String user, int level, int day, List<QuizVO> quiz) {
            this.user = user;
            this.level = level;
            this.day = day;
            keys = new int[quiz.size()];
            sizes = new int[quiz.size()];
            for (int i = 0; i < quiz.size(); i++) {
                QuizVO q = quiz.get(i);
                keys[i] = q.getOptions().indexOf(q.getWord().getWordMean());
                sizes[i] = q.getOptions().size();
                if (keys[i] < 0) throw new IllegalStateException("Missing answer");
            }
        }
    }

    @GetMapping("/quiz")
    public void quiz(@RequestParam("level") int level, @RequestParam("day") int day,
                     Model model, HttpSession session, Authentication auth) {
        List<QuizVO> questions = service.getQuizList(level, day);
        Attempt attempt = new Attempt(auth.getName(), level, day, questions);
        synchronized (WebUtils.getSessionMutex(session)) {
            session.setAttribute(ACTIVE, attempt);
        }
        model.addAttribute("attemptId", attempt.id);
        model.addAttribute("quizList", questions);
        model.addAttribute("level", level);
        model.addAttribute("day", day);
    }

    @PostMapping(value="/saveScore", produces="application/json")
    @ResponseBody
    public ResponseEntity<int[]> saveScore(@RequestParam("attemptId") String id,
            @RequestParam("answers") int[] answers, HttpSession session, Authentication auth) {
        if (auth == null || !auth.isAuthenticated()) return ResponseEntity.status(401).build();
        synchronized (WebUtils.getSessionMutex(session)) {
            Attempt a = (Attempt) session.getAttribute(ACTIVE);
            if (a == null || !a.id.equals(id) || !a.user.equals(auth.getName()))
                return ResponseEntity.status(409).build();
            if (answers.length == 0 || answers.length != a.keys.length)
                return ResponseEntity.badRequest().build();
            int correct = 0;
            for (int i = 0; i < answers.length; i++) {
                if (answers[i] < 0 || answers[i] >= a.sizes[i])
                    return ResponseEntity.badRequest().build();
                if (answers[i] == a.keys[i]) correct++;
            }
            ScoreVO score = new ScoreVO();
            score.setUserId(a.user);
            score.setLevel(a.level);
            score.setDay(a.day);
            score.setScore((int) Math.round(100.0 * correct / answers.length));
            service.registerScore(score);
            session.removeAttribute(ACTIVE);
            return ResponseEntity.ok(a.keys);
        }
    }
}
