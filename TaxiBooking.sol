
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TaxiBooking{
    //enum that represents the states of the booking during the journey
    enum BookingStatus{
        //booking created
        Requested,
        //drivers accepts the journey
        Accepted,
        //both passenger and drivers confirm the end of the journey
        Completed,
        //payment released
        Paid
    }

    struct Booking {
    // variables for the contract
        //address for the passenger's and driver's wallet
      address passenger;
      address driver;
      // uint256 that stores an unsigned integer for the payment
      uint256 fare;
      //boolean to check stated of journey before releasing payment
      bool driverCompleted;
      bool passengerConfirmed;
      //boolean to check if payments has been relased to avoid double payment
      bool paymentReleased;
      //current booking status
      BookingStatus status;
    }

    uint256 public bookingCount;

    mapping(uint256 => Booking) public bookings;


}