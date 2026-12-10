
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

        //function that can receive payment in ETH
        function bookTaxi() public payable {

        //Checks that the payment is in wei and greater than zero    
        require(msg.value > 0, "Fare must be higher than zero");

        //Generates the booking ID
        bookingCount++;

        //creates a new booking and stores in the mapping
        bookings[bookingCount] = Booking({
            //Wallet address calling the function
            passenger: msg.sender,
            // (0) means that there is no driver assigned yet
            driver: address(0),
            //receives the payment 
            fare: msg.value,
            //boolean set to false to represent that neither of them confirmed the end of the journey
            driverCompleted: false,
            passengerConfirmed: false,
            //boolean set to false to track when paymen was released and avoid double payment
            paymentReleased: false,
            //set the initial state of the booking status
            status: BookingStatus.Requested
        });
        //creates a record every time a booking is created
         emit BookingCreated(bookingCount, msg.sender, msg.value);
    }
    //variables for the event we want to record
    event BookingCreated(
        uint256 bookingId,
        address passenger,
        uint256 fare
    );

    event BookingAccepted(uint256 bookingId, address driver);

    uint256 public bookingCount;

    mapping(uint256 => Booking) public bookings;

    function acceptBooking(uint256 _bookingId) public {
        Booking storage booking = bookings[_bookingId];

        require(_bookingId > 0 && _bookingId <= bookingCount, "The booking does not exists");
        require(booking.status == BookingStatus.Requested, "The booking is not available");

        booking.driver = msg.sender;
        booking.status = BookingStatus.Accepted;

        emit BookingAccepted(_bookingId, msg.sender);

    }



   
}