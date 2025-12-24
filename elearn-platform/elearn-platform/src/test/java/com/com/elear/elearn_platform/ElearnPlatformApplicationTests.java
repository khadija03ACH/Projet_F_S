package com.com.elear.elearn_platform;

import org.junit.jupiter.api.Test;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
class ElearnPlatformApplicationTests {

	@Test
	void contextLoads() {

        WebDriver DRIVER =new ChromeDriver();
        DRIVER.get("https://www.google.com");
        DRIVER.quit();
	}

}
