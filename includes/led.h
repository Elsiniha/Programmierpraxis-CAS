#ifndef LED_H
#define LED_H

typedef enum{
    D2,
    D3,
    D4,
    D5,
}LedId;

typedef enum{
    EIN,
    AUS
}LedStatus;

/// @brief Initialize the LED with the respective Code on the PCB
/// @param id 
/// @return 
int init_led(LedId id);

/// @brief Write the led to a specific value on/off
/// @param id 
/// @param ein_aus 
/// @return 
int write_led(LedId id, LedStatus ein_aus);

/// @brief Swicht the status of the led independant of the current status
/// @param id 
/// @return 
int led_toggle(LedId id);

/// @brief Display the pattern of the currently light leds
/// @param pattern 
/// @return 
// int display_led_pattern(uint8_t* pattern);

/// @brief All leds change their status synchronously
/// @param  
/// @return 
int toggle_all_leds(void);

#endif /* LED_H */