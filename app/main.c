// Training         LED template 
// Date:            13.11.2026 /
// Name:            Elias Haller

#define F_CPU 1000000UL
// #define MAX_COUNT 15
// #define S3_Mask (1<<PINE0)
// #define S4_Mask (1<<PINE1)

#include "led.h"
#include <util/delay.h>
// #include <avr/io.h>
// #include <stdio.h>

// int counter(char up);
// int dispay_conut_on_led(uint8_t count);

// int current_count = 0;

int main(void) {

    init_led(D2);
    init_led(D3);
    init_led(D4);
    init_led(D5);

    write_led(D2, EIN);
    write_led(D3, AUS);
    write_led(D4, EIN);
    write_led(D5, AUS);
    _delay_ms(2000);

    while(1){
        
        toggle_all_leds();

        _delay_ms(500);
        

    }
}

// Two of the four leds alternate in blinking
// int blink_shifting(){
//     PORTD |= (1<<PORTD4);
//     PORTD |= (1<<PORTD6);

    
//     while (1) {
//         _delay_ms(500);
//         PORTD = ~PORTD;
//     }

//     return 0;
// }

// //Led running from left to right and back
// int blink_runner(){

//     PORTD |= (1<<PORTD4);
//     while(1){

//         for(int i = 0; i < 3; i++){
//             _delay_ms(250);
//             PORTD = PORTD<<1;
//         }

//         for(int i = 0; i < 3; i++){
//             _delay_ms(250);
//             PORTD = PORTD>>1;
//         }
//     }

//     return 0;
// }

// //Conting up and restarting the account if the displayable range of the led is reached
// int counter(char up){
//     if(up == 1){
//         current_count += 1;

//         if (current_count > MAX_COUNT) {
//             current_count = 0;
//         }
//     }
//     else{
//         if(current_count == 0){
//             current_count = 15;
//         }
//         else{
//             current_count -= 1;
//         }
//     }
//     return 0;
// }

// //Display Count as LED pattern
// int dispay_conut_on_led(uint8_t count){
//     char pattern[] =  {0, 0, 0, 0}; 
     
//     for(int i = 0; i < 4; i++){
//         if(count % 2 == 1){
//             pattern[i] = 1;
//         }else{
//             pattern[i] = 0;
//         }

//         if(count <= 1){
//             return 0;
//         }
//         else{
//             count /= 2;
//         }

//     }

//     if(pattern[0] == 1){
//         DDRD |= (1<<DD4);
//     }
//     if(pattern[1] == 1){
//         DDRD |= (1<<DD5);
//     }
//     if(pattern[2] == 1){
//         DDRD |= (1<<DD6);
//     }
//     if(pattern[3] == 1){
//         DDRD |= (1<<DD7);
//     }

//     return 0;
// }