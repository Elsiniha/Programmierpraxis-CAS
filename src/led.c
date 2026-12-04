#include "led.h"
#include <avr/io.h>
#include <stdio.h>
#include <util/delay.h>

static uint8_t ledPinmask(LedId id){
    switch(id){
        case D2:
            return (1 << PD4);
        case D3:
            return (1 << PD5);
        case D4:
            return (1 << PD6);
        case D5:
            return (1 << PD7);

        default:
            return 0;
    }
}


int init_led(LedId id){
    uint8_t pinMask = ledPinmask(id);

    if(pinMask == 0){
        return 1;
    }

    PORTD &= ~pinMask;
    DDRD |= pinMask;

    return 0;

}

int write_led(LedId id, LedStatus ein_aus){
    uint8_t pinMask = ledPinmask(id);

    if(ein_aus == EIN){
        PORTD |= pinMask;
    }
    else{
        PORTD &= ~pinMask;
    }
    
    _delay_ms(50);
    
    if((PIND & (1 << pinMask)) != 0 && ein_aus == EIN){
        return 0;
    }
    else if((PIND & (1 << pinMask)) == 0 && ein_aus == AUS){
        return 0;
    }
    else{
        return 1;
    }
}

int led_toggle(LedId id){
    uint8_t pinMask = ledPinmask(id);

    if(pinMask == 0){
        return 1;
    }

    if((PIND & pinMask) != 0){
        return write_led(id, AUS);
    }
    else{
        return write_led(id, EIN);
    }
}

// int display_led_pattern(uint8_t *pattern){
//     *pattern = (PIND >> 4);
//     return 0;
// }

int toggle_all_leds(void){
    led_toggle(D2);
    led_toggle(D3);
    led_toggle(D4);
    led_toggle(D5);
}