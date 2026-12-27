package org.zerock.controller;

import java.util.*;
import java.lang.reflect.Proxy;
import org.junit.Test;
import static org.junit.Assert.*;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.ui.ExtendedModelMap;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.zerock.domain.*;
import org.zerock.service.WordService;

public class WordControllerTest {
    private final WordController controller = new WordController();
    private final MockHttpSession session = new MockHttpSession();
    private final Authentication user = login("student");
    private final List<ScoreVO> saved = new ArrayList<>();

    private Authentication login(String name) {
        return new UsernamePasswordAuthenticationToken(name, null, Collections.emptyList());
    }

    private String start(int count) {
        WordVO word = new WordVO();
        word.setWordMean("apple");
        QuizVO q = new QuizVO();
        q.setWord(word);
        q.setOptions(Arrays.asList("pear", "apple"));
        controller.setService((WordService) Proxy.newProxyInstance(WordService.class.getClassLoader(),
            new Class<?>[]{WordService.class}, (proxy, method, args) -> {
                if ("getQuizList".equals(method.getName())) return Collections.nCopies(count, q);
                if ("registerScore".equals(method.getName())) saved.add((ScoreVO) args[0]);
                else throw new AssertionError(method);
                return null;
            }));
        ExtendedModelMap model = new ExtendedModelMap();
        controller.quiz(2, 3, model, session, user);
        return (String) model.get("attemptId");
    }

    @Test public void roundsScoreAndSavesOnce() {
        String id = start(3);
        int[] answers = {1,0,1};
        assertArrayEquals(new int[]{1,1,1}, controller.saveScore(id, answers, session, user).getBody());
        assertEquals(409, controller.saveScore(id, answers, session, user).getStatusCodeValue());
        assertEquals(1, saved.size());
        ScoreVO s = saved.get(0);
        assertEquals("student", s.getUserId());
        assertEquals(2, s.getLevel());
        assertEquals(3, s.getDay());
        assertEquals(67, s.getScore());
    }

    @Test public void rejectsEmptyQuiz() {
        assertEquals(400, controller.saveScore(start(0), new int[0], session, user).getStatusCodeValue());
        assertTrue(saved.isEmpty());
    }

    @Test public void validatesAllChoices() {
        String id = start(2);
        for (int[] a : new int[][]{{1},{0,-1},{2,0},{1,0,1}})
            assertEquals(400, controller.saveScore(id, a, session, user).getStatusCodeValue());
        assertTrue(saved.isEmpty());
    }

    @Test public void checksIdentityAndActiveAttempt() {
        String old = start(1);
        String id = start(1);
        int[] a = {0};
        assertEquals(409, controller.saveScore(old, a, session, user).getStatusCodeValue());
        assertEquals(409, controller.saveScore(id, a, session, login("other")).getStatusCodeValue());
        assertEquals(401, controller.saveScore(id, a, session, null).getStatusCodeValue());
        assertTrue(saved.isEmpty());
    }
}
