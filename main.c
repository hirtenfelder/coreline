#include "pico/bootrom.h"
#include "lib/pico_rp2350.h"
#include "lib/lcd_st7735s.h"
#include "wshare_lcd/LCD_1in8.h"
#include "lib/ublox_neo6m.h"
#include "lib/bk_dht22.h"
#include "pico/multicore.h"
#include <stdlib.h>
#include <string.h>

#define BG          0x0841
#define PANEL       0x10A2
#define MUTED       0x7BEF
#define ACCENT      0x07FF
#define BAR_BG      0x2124

static float temperature_c = 0.0f;
static float humidity_pct = 0.0f;
static char clock_text[12] = "--:--:--";
static int speed_kmh = 0;
static bool sensors_valid = false;
static bool gps_fix_valid = false;

static void draw_dashboard(void);
static void do_temperature(dht22_data_t *dht22_data);
static void do_gps(void);

void core1_entry(void) {
    while (true) do_gps();
}

int main(void) {
    pico_rp2350_init();
    if (lcd_st7735s_lock()) {
        draw_dashboard();
        lcd_st7735s_unlock();
    }
    multicore_launch_core1(core1_entry);

    dht22_data_t dht22_data;
    while (true) {
        do_temperature(&dht22_data);
        sleep_ms(2000); /* DHT22 requires at least 2 seconds between reads. */
    }
}

static void draw_dashboard(void) {
    Paint_Clear(BG);

    /* Header: GPS time */
    UWORD gps_color = gps_fix_valid ? GREEN : RED;
    Paint_DrawString_EN(8, 7, "GPS", &Font12, gps_color, BG);
    Paint_DrawString_EN(102, 7, clock_text, &Font12, WHITE, BG);
    Paint_DrawLine(8, 24, 152, 24, PANEL, DOT_PIXEL_1X1, LINE_STYLE_SOLID);

    /* Large, easy-to-read speed readout (bounded to the requested 0-99). */
    char speed_text[3];
    if (gps_fix_valid) {
        snprintf(speed_text, sizeof(speed_text), "%02d", speed_kmh);
    } else {
        snprintf(speed_text, sizeof(speed_text), "--");
    }
    Paint_DrawString_EN(38, 27, speed_text, &Font72, WHITE, BG);
    Paint_DrawString_EN(114, 73, "km/h", &Font12, MUTED, BG);

    /* Progress bar scales from 0 to 99 km/h. */
    Paint_DrawRectangle(14, 101, 146, 109, BAR_BG, DOT_PIXEL_1X1, DRAW_FILL_FULL);
    int fill_end = 14 + (speed_kmh * 132) / 99;
    if (fill_end > 14) {
        Paint_DrawRectangle(14, 101, fill_end, 109, ACCENT, DOT_PIXEL_1X1, DRAW_FILL_FULL);
    }

    /* Bottom sensor strip with simple thermometer and humidity-drop icons. */
    Paint_DrawLine(8, 111, 152, 111, PANEL, DOT_PIXEL_1X1, LINE_STYLE_SOLID);
    Paint_DrawCircle(16, 121, 4, RED, DOT_PIXEL_1X1, DRAW_FILL_FULL);
    Paint_DrawLine(16, 113, 16, 121, RED, DOT_PIXEL_2X2, LINE_STYLE_SOLID);
    char temp_text[12];
    if (sensors_valid) {
        snprintf(temp_text, sizeof(temp_text), "%.1fC", temperature_c);
    } else {
        snprintf(temp_text, sizeof(temp_text), "--.-C");
    }
    Paint_DrawString_EN(25, 114, temp_text, &Font12, WHITE, BG);

    Paint_DrawCircle(91, 121, 4, ACCENT, DOT_PIXEL_1X1, DRAW_FILL_FULL);
    Paint_DrawLine(91, 113, 87, 119, ACCENT, DOT_PIXEL_2X2, LINE_STYLE_SOLID);
    Paint_DrawLine(91, 113, 95, 119, ACCENT, DOT_PIXEL_2X2, LINE_STYLE_SOLID);
    char humidity_text[12];
    if (sensors_valid) {
        snprintf(humidity_text, sizeof(humidity_text), "%.1f%%", humidity_pct);
    } else {
        snprintf(humidity_text, sizeof(humidity_text), "--.-%%");
    }
    Paint_DrawString_EN(101, 114, humidity_text, &Font12, WHITE, BG);

    lcd_st7735s_present();
}

static void do_temperature(dht22_data_t *dht22_data) {
    if (!dht22_read(dht22_data)) {
        printf("DHT22 read failed\n");
        return;
    }
    printf("Temperature: %.1f C, Humidity: %.1f %%\n", dht22_data->temperature, dht22_data->humidity);
    if (lcd_st7735s_lock()) {
        temperature_c = dht22_data->temperature;
        humidity_pct = dht22_data->humidity;
        sensors_valid = true;
        draw_dashboard();
        lcd_st7735s_unlock();
    }
}

static void do_gps(void) {
    if (!ublox_neo6m_read_next_nmea_sentence()) {
        return;
    }
    ublox_neo6m_parse_nmea_sentence();

    const char *status = ublox_neo6m_get_status();
    const char *speed_text = ublox_neo6m_get_speed_kmh();
    const char *time_text = ublox_neo6m_get_timestamp();
    int parsed_speed = (strcmp(status, "A") == 0) ? atoi(speed_text) : 0;
    if (parsed_speed < 0) {
        parsed_speed = 0;
    }
    if (parsed_speed > 99) {
        parsed_speed = 99;
    }

    if (lcd_st7735s_lock()) {
        speed_kmh = parsed_speed;
        gps_fix_valid = strcmp(status, "A") == 0;
        snprintf(clock_text, sizeof(clock_text), "%s", time_text);
        draw_dashboard();
        lcd_st7735s_unlock();
    }
}
